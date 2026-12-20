// Timeline of disclosures: what was hidden, how it came to light and the
// original paper. Entries added by readers (table research_timeline) follow.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/erklaert/enthuellungen.dart';
import '../../services/research_timeline_service.dart';
import '../../widgets/merk_knopf.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../vorhang/tools/power_tools.dart' show LeaksSearchScreen;
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';
import '../../widgets/restriction_gate.dart';

/// Entries of the first version; the list above tells the same cases.
const zeitleisteAlt = {
  'Snowden NSA-Enthuellungen',
  'WikiLeaks Iraq War Logs',
  'Cambridge Analytica Skandal',
  'Panama Papers',
  'Pentagon Papers',
  'Watergate-Skandal',
};

class ResearchTimelineScreen extends StatefulWidget {
  const ResearchTimelineScreen({super.key});

  @override
  State<ResearchTimelineScreen> createState() => _ResearchTimelineScreenState();
}

class _ResearchTimelineScreenState extends State<ResearchTimelineScreen> {
  String _filter = '';
  List<TimelineEventV2> _ergaenzt = const [];

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final alle = await ResearchTimelineService.instance.fetchEvents(limit: 100);
    if (!mounted) return;
    setState(() => _ergaenzt =
        alle.where((e) => !zeitleisteAlt.contains(e.title)).toList());
  }

  Future<void> _vorschlagen() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121317),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: const SafeArea(child: ZeitleisteVorschlag()),
      ),
    );
    if (ok != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Danke. Dein Vorschlag ist angekommen und wird vor dem '
            'Erscheinen geprüft.')));
    await _laden();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Zeitleiste der Enthüllungen',
        children: [
          const Text(
            'Hier stehen Fälle, in denen Verschwiegenes ans Licht kam. Zu '
            'jedem gibt es ein Originaldokument oder eine Seite, die alle '
            'Quellen nennt.',
            style: erklaertText,
          ),
          const SizedBox(height: 12),
          FilterZeile(
            namen: const ['', ...enthuellungFilter],
            gewaehlt: _filter,
            onWahl: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 8),
          for (final e in enthuellungen)
            if (_filter.isEmpty || e.filter.contains(_filter))
              BildZeile(
                oben: '${e.jahr}',
                titel: e.titel,
                unter: e.filter.join(', '),
                bild: e.bild?.datei,
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => EnthuellungScreen(e)),
                ),
              ),
          if (_filter.isEmpty && _ergaenzt.isNotEmpty) ...[
            const WissenTitel('Von Lesern ergänzt'),
            for (final e in _ergaenzt) _Ergaenzt(e),
          ],
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _vorschlagen,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Ereignis vorschlagen'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const LeaksSearchScreen()),
            ),
            icon: const Icon(Icons.search_rounded),
            label: const Text('In Enthüllungen suchen'),
          ),
        ],
      );
}

class EnthuellungScreen extends StatelessWidget {
  const EnthuellungScreen(this.fall, {super.key});
  final Enthuellung fall;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: fall.titel,
        children: [
          Text('Bekannt geworden ${fall.jahr}', style: erklaertSub),
          MerkKnopf(quelle: 'erklaert', id: 'zeitleiste/${fall.id}'),
          const SizedBox(height: 6),
          if (fall.bild != null) AktenBildKarte(WBWorld.materie, fall.bild!),
          const WissenTitel('Was verborgen war'),
          Text(fall.geheim, style: erklaertText),
          const WissenTitel('Wie es ans Licht kam'),
          Text(fall.wie, style: erklaertText),
          const WissenTitel('Was daraus wurde'),
          Text(fall.folge, style: erklaertText),
          const WissenTitel('Das Dokument dazu'),
          QuelleLink(fall.dokument.name, fall.dokument.url),
          VerweisListe(fall.verweise, titel: 'In der App weiterlesen'),
        ],
      );
}

class _Ergaenzt extends StatelessWidget {
  const _Ergaenzt(this.e);
  final TimelineEventV2 e;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (e.imageUrl != null && e.imageUrl!.startsWith('https://'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(e.imageUrl!,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
              ),
            Text(e.dateDisplay,
                style: const TextStyle(color: erklaertGold, fontSize: 14)),
            Text(e.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(e.description, style: erklaertText),
            for (final q in e.sources)
              if (q.startsWith('http'))
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(q),
                      mode: LaunchMode.externalApplication),
                  child: Text('Quelle: ${Uri.parse(q).host}'),
                ),
          ],
        ),
      );
}

/// Categories the table accepts.
const _arten = <String, String>{
  'government': 'Staat',
  'leak': 'Unterlagen',
  'whistleblower': 'Hinweisgeber',
  'technology': 'Technik',
  'society': 'Gesellschaft',
};

class ZeitleisteVorschlag extends StatefulWidget {
  const ZeitleisteVorschlag({super.key});

  @override
  State<ZeitleisteVorschlag> createState() => _ZeitleisteVorschlagState();
}

class _ZeitleisteVorschlagState extends State<ZeitleisteVorschlag> {
  final _titel = TextEditingController();
  final _jahr = TextEditingController();
  final _text = TextEditingController();
  final _quelle = TextEditingController();
  String _art = 'government';
  String _fehler = '';
  bool _laeuft = false;

  @override
  void dispose() {
    _titel.dispose();
    _jahr.dispose();
    _text.dispose();
    _quelle.dispose();
    super.dispose();
  }

  Future<void> _senden() async {
    final jahr = int.tryParse(_jahr.text.trim());
    final quellen = _quelle.text
        .split(RegExp(r'[\s,]+'))
        .where((q) => q.startsWith('http'))
        .toList();
    final fehler = _titel.text.trim().isEmpty || _text.text.trim().isEmpty
        ? 'Bitte gib dem Ereignis einen Titel und beschreibe es kurz.'
        : jahr == null || jahr < 1 || jahr > DateTime.now().year
            ? 'Bitte schreib das Jahr als Zahl, zum Beispiel 1971.'
            : quellen.isEmpty
                ? 'Bitte nenn mindestens eine Quelle mit vollständiger '
                    'Adresse.'
                : '';
    setState(() {
      _fehler = fehler;
      _laeuft = fehler.isEmpty;
    });
    if (fehler.isNotEmpty) return;
    final ok = await ResearchTimelineService.instance.suggestEvent(
      title: _titel.text.trim(),
      dateDisplay: '$jahr',
      dateSort: DateTime(jahr!),
      description: _text.text.trim(),
      category: _art,
      sources: quellen,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _laeuft = false;
      _fehler = 'Das Senden hat nicht geklappt. Du musst dafür angemeldet und '
          'mit dem Internet verbunden sein. Dein Text bleibt hier stehen.';
    });
  }

  Widget _feld(TextEditingController c, String name,
          {int zeilen = 1, TextInputType? tastatur}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          maxLines: zeilen,
          keyboardType: tastatur,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            labelText: name,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const WissenTitel('Ereignis vorschlagen'),
            _feld(_titel, 'Titel'),
            _feld(_jahr, 'Jahr', tastatur: TextInputType.number),
            _feld(_text, 'Was kam ans Licht?', zeilen: 4),
            _feld(_quelle, 'Adresse der Quelle', tastatur: TextInputType.url),
            Wrap(spacing: 8, children: [
              for (final a in _arten.entries)
                ChoiceChip(
                  label: Text(a.value),
                  selected: _art == a.key,
                  onSelected: (_) => setState(() => _art = a.key),
                ),
            ]),
            if (_fehler.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(_fehler, style: erklaertText),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _laeuft ? null : _senden,
              child: Text(_laeuft ? 'Wird gesendet' : 'Senden'),
            ),
          ],
        ),
      );
}
