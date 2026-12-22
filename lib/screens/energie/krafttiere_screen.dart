// Power animals: what people told about them, how they live, and a question.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/krafttier_bilder.dart';
import '../../data/krafttiere.dart';
import '../../services/eigene_worte.dart';
import '../../services/spirit_store.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_bild_kachel.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../ursprung/planet/artenvielfalt_screen.dart';
import 'calculators/shamanic_guided_journey_screen.dart';
import '../../widgets/restriction_gate.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);

/// Opens the list and returns the animal that was chosen.
Future<Krafttier?> waehleKrafttier(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<Krafttier>(
        builder: (_) => const KrafttiereScreen(auswahl: true)));

class KrafttiereScreen extends StatelessWidget {
  const KrafttiereScreen({super.key, this.auswahl = false});

  final bool auswahl;

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF080609),
        appBar: WBGlassAppBar(
          world: WBWorld.energie,
          title: auswahl ? 'Krafttier wählen' : 'Krafttiere',
        ),
        body: KrafttierListe(
          onGewaehlt:
              auswahl ? (tier) => Navigator.of(context).pop(tier) : null,
        ),
      );
}

class KrafttierListe extends StatefulWidget {
  const KrafttierListe({super.key, this.onGewaehlt});

  /// Choosing an animal instead of reading about it.
  final ValueChanged<Krafttier>? onGewaehlt;

  @override
  State<KrafttierListe> createState() => _KrafttierListeState();
}

class _KrafttierListeState extends State<KrafttierListe> {
  String _suche = '';

  void _antippen(Krafttier tier) {
    final gewaehlt = widget.onGewaehlt;
    if (gewaehlt != null) {
      gewaehlt(tier);
      return;
    }
    Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => KrafttierSeite(tier: tier)));
  }

  @override
  Widget build(BuildContext context) {
    final tiere = krafttiereMit(_suche);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: tiere.length + 1,
      itemBuilder: (context, i) {
        if (i > 0) return _zeile(tiere[i - 1]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Viele Völker kennen Tiere als Begleiter und Beschützer, jedes '
              'auf seine Weise. Das Wort Krafttier ist jung. Es wurde durch '
              'Michael Harner bekannt, der in den 1980er Jahren Reisen mit '
              'der Trommel lehrte. Welches Tier zu dir gehört, sagt dir keine '
              'Liste. Schau, welches dich anspricht.',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 14),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Tier oder Eigenschaft suchen, zum Beispiel Mut',
                hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: _gold),
              ),
              onChanged: (v) => setState(() => _suche = v),
            ),
            const SizedBox(height: 14),
            if (tiere.isEmpty)
              const Text('Dazu ist hier kein Tier zu finden.', style: _text),
          ],
        );
      },
    );
  }

  Widget _zeile(Krafttier tier) {
    final bild = krafttierBilder[tier.name];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _antippen(tier),
        child: WBPanel(
          world: WBWorld.energie,
          child: Row(
            children: [
              if (bild != null)
                WBBildKachel(bild.datei, breite: 72, hoehe: 72)
              else
                const SizedBox(
                    width: 72,
                    height: 72,
                    child: Icon(Icons.pets, color: _gold)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tier.name,
                        style: const TextStyle(
                            color: _gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(tier.eigenschaften.join(', '),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KrafttierSeite extends StatelessWidget {
  const KrafttierSeite({super.key, required this.tier});

  final Krafttier tier;

  @override
  Widget build(BuildContext context) {
    final bild = krafttierBilder[tier.name];
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF080609),
      appBar: WBGlassAppBar(world: WBWorld.energie, title: tier.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (bild != null) AktenBildKarte(WBWorld.energie, bild),
          const SizedBox(height: 14),
          Text(tier.eigenschaften.join(', '),
              style: const TextStyle(
                  color: _gold, fontSize: 16, fontWeight: FontWeight.w700)),
          const WissenTitel('So lebt es'),
          Text(tier.natur, style: _text),
          QuelleLink('${tier.name} bei Wikipedia', tier.naturUrl),
          const WissenTitel('Was Menschen erzählen'),
          Text(tier.sage, style: _text),
          if (tier.sageUrl != tier.naturUrl)
            QuelleLink('${tier.sageTitel} bei Wikipedia', tier.sageUrl),
          const SizedBox(height: 16),
          _KrafttierVerbindung(tier: tier),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => BiodiversityScreen(suche: tier.latein))),
            child: const Text('Wo es gerade gesehen wurde'),
          ),
        ],
      ),
    );
  }
}

/// What this animal has to do with the user: own journeys it showed up in,
/// the own collection and a journey with it.
class _KrafttierVerbindung extends StatefulWidget {
  const _KrafttierVerbindung({required this.tier});

  final Krafttier tier;

  @override
  State<_KrafttierVerbindung> createState() => _KrafttierVerbindungState();
}

class _KrafttierVerbindungState extends State<_KrafttierVerbindung> {
  /// Own journeys in which the animal was met: date and the own message.
  List<(DateTime?, String)> _reisen = const [];
  bool _inSammlung = false;
  bool _geladen = false;

  String get _name => widget.tier.name.toLowerCase();

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    try {
      final reisen = await SpiritStore.of('shamanic_journeys').rows();
      final tiere = await SpiritStore.of('shamanic_power_animals').rows();
      if (!mounted) return;
      setState(() {
        _reisen = [
          for (final r in reisen)
            if ([
              for (final b in (r['encountered_beings'] as List? ?? const []))
                '$b'.toLowerCase()
            ].any((b) => b.contains(_name)))
              (
                DateTime.tryParse('${r['journeyed_at']}')?.toLocal(),
                '${r['message'] ?? r['experience'] ?? ''}'.trim(),
              )
        ];
        _inSammlung = tiere
            .any((r) => '${r['animal'] ?? ''}'.trim().toLowerCase() == _name);
        _geladen = true;
      });
    } catch (e) {
      debugPrint('Krafttier-Verbindungen nicht geladen: $e');
      if (mounted) setState(() => _geladen = true);
    }
  }

  Future<void> _aufnehmen() async {
    final melden = ScaffoldMessenger.of(context);
    try {
      final alle = await SpiritStore.of('shamanic_power_animals').rows();
      await SpiritStore.of('shamanic_power_animals').insert({
        'animal': widget.tier.name,
        'qualities': widget.tier.eigenschaften,
        'message': null,
        'gifts': null,
        'is_active': alle.isEmpty,
        'updated_at': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() => _inSammlung = true);
      melden.showSnackBar(SnackBar(
          content: Text('${widget.tier.name} steht jetzt bei deinen '
              'Krafttieren. Auf der Schamanen-Reise begleitet es dich.')));
    } catch (e) {
      melden.showSnackBar(const SnackBar(
          content: Text('Das hat nicht geklappt. Versuch es noch einmal.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tier = widget.tier;
    final reisen = _reisen;
    final steht = 'Dieses Tier steht für ${tier.eigenschaften.join(', ')}.';
    var meaning = steht;
    if (reisen.isNotEmpty) {
      final wie =
          reisen.length == 1 ? 'einer Reise' : '${reisen.length} Reisen';
      meaning = '$steht Es ist dir schon auf $wie begegnet.';
      final notiz = reisen.first.$2;
      if (notiz.isNotEmpty) {
        meaning = '$meaning Zuletzt hast du dazu geschrieben: '
            '„${kuerzeZitat(notiz, max: 140)}“';
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpiritForYou(
          meaning: meaning,
          today: 'Achte heute darauf, ob dir dieses Tier begegnet, '
              'draußen, in einem Bild oder in einem Gespräch.',
          question: tier.frage,
          source: 'Krafttier',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ShamanicGuidedJourneyScreen(tier: tier.name))),
          icon: const Icon(Icons.nightlight_round),
          label: Text('Mit ${tier.name} auf Schamanen-Reise'),
        ),
        if (_geladen && !_inSammlung) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _aufnehmen,
            icon: const Icon(Icons.pets_outlined),
            label: const Text('Zu meinen Krafttieren'),
          ),
        ],
        if (_geladen && _inSammlung)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Steht bei deinen Krafttieren.',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
          ),
      ],
    );
  }
}
