// "Stimmt das?": what published fact checks say about a claim.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/claim_check.dart';
import '../../services/recherche_tief_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'kaninchenbau/models/thread.dart' show FactCheck;
import 'recherche_tief/rt_staerke.dart';
import 'recherche_tief/tiefer_graben_screen.dart';
import '../../widgets/restriction_gate.dart';

Future<void> openSource(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.isScheme('https') && !uri.isScheme('http')) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('open source: $e');
  }
}

/// Searches once per claim and shows the result.
class ClaimCheckView extends StatefulWidget {
  const ClaimCheckView(this.claim, {super.key});

  final String claim;

  @override
  State<ClaimCheckView> createState() => _ClaimCheckViewState();
}

class _ClaimCheckViewState extends State<ClaimCheckView> {
  // Chat cards are built again while scrolling.
  static final _known = <String, Future<ClaimCheck>>{};

  Future<ClaimCheck> get _check =>
      _known.putIfAbsent(widget.claim, () => checkClaim(widget.claim));

  Widget _side(String title, List<FactCheck> checks) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          if (checks.isEmpty)
            const Text('Nichts gefunden.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          for (final c in checks)
            InkWell(
              onTap: () => openSource(c.url ?? ''),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(c.claim,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14)),
                    PlainText(
                      quellenlageZeile(c.publisher, c.verdict,
                          claim: c.claim),
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<ClaimCheck>(
        future: _check,
        builder: (context, snap) {
          const grey = TextStyle(color: Colors.white70, fontSize: 14);
          if (snap.hasError) {
            return Row(
              children: [
                const Expanded(
                    child: Text('Die Suche antwortet nicht.', style: grey)),
                TextButton(
                  onPressed: () => setState(() => _known.remove(widget.claim)),
                  child: const Text('Noch einmal'),
                ),
              ],
            );
          }
          final r = snap.data;
          if (r == null) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Suche veröffentlichte Prüfungen …', style: grey),
            );
          }
          if (r.empty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dazu gibt es noch keine veröffentlichte Prüfung. '
                  'Das heißt nicht, dass es stimmt oder falsch ist.',
                  style: grey,
                ),
                OriginalSourcesView(widget.claim),
              ],
            );
          }
          return Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _side('Die andere Version', r.pro),
                _side('Die offizielle Version', r.contra),
                if (r.open.isNotEmpty) _side('Mehrere Versionen', r.open),
                const SizedBox(height: 8),
                const Text(
                    'Achte darauf, ob wirklich deine Aussage geprüft wurde. '
                    'Du entscheidest selbst.',
                    style: grey),
                OriginalSourcesView(widget.claim),
              ],
            ),
          );
        },
      );
}

/// Original sources about a claim (laws, rulings, studies, archive documents)
/// before reports, each with its evidence strength, and a way to dig deeper.
/// Used under the fact checks, also on "Quellenlage" cards in the chats.
class OriginalSourcesView extends StatefulWidget {
  const OriginalSourcesView(this.claim, {super.key, this.service});

  final String claim;
  final RechercheTiefService? service;

  @override
  State<OriginalSourcesView> createState() => _OriginalSourcesViewState();
}

class _OriginalSourcesViewState extends State<OriginalSourcesView> {
  // Chat cards are built again while scrolling.
  static final _known = <String, Future<RtEvidence>>{};

  Future<RtEvidence> get _evidence => _known.putIfAbsent(widget.claim,
      () => (widget.service ?? RechercheTiefService()).belege(widget.claim));

  @override
  Widget build(BuildContext context) => FutureBuilder<RtEvidence>(
        future: _evidence,
        builder: (context, snap) {
          const grey = TextStyle(color: Colors.white70, fontSize: 14);
          final children = <Widget>[
            const SizedBox(height: 14),
            const Text('Quellenlage',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ];
          if (snap.hasError) {
            children.add(Row(
              children: [
                const Expanded(
                    child: Text('Die Quellen antworten gerade nicht.',
                        style: grey)),
                TextButton(
                  onPressed: () => setState(() => _known.remove(widget.claim)),
                  child: const Text('Noch einmal'),
                ),
              ],
            ));
          } else if (!snap.hasData) {
            children.add(const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Suche Gesetze, Urteile, Studien und Berichte …',
                  style: grey),
            ));
          } else {
            final ev = snap.data!;
            final top = ev.items.take(3).toList();
            if (top.isEmpty) {
              children.add(const Text(
                  'Keine passende Quelle gefunden. Die Aussage bleibt offen.',
                  style: grey));
            }
            for (final i in top) {
              children.add(Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText('${i.kindLabel}: ${i.title}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14)),
                    if (i.excerpt.isNotEmpty)
                      PlainText(i.excerpt,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: grey),
                    RtSourceLine(i.source, i.url),
                  ],
                ),
              ));
            }
          }
          children.add(Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => TieferGrabenScreen(topic: widget.claim)),
              ),
              child:
                  const Text('Mehr dazu: andere Seite, Widersprüche, Spuren'),
            ),
          ));
          return Material(
            type: MaterialType.transparency,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children),
          );
        },
      );
}

/// Claims to tap on an empty page.
const claimExamples = <WBWorld, List<String>>{
  WBWorld.materie: _materieExamples,
  WBWorld.vorhang: _vorhangExamples,
};

const _vorhangExamples = [
  'Unterschwellige Werbung steuert, was wir kaufen',
  'Das Milgram-Experiment wurde gefälscht',
  'Disney versteckt Botschaften in Filmen',
  'Die Mondlandung wurde im Studio gedreht',
  'Wir nutzen nur zehn Prozent unseres Gehirns',
];

const _materieExamples = [
  'Handystrahlung macht Krebs',
  'Alles gehört BlackRock',
  'Agenda 2030 schafft das Eigentum ab',
  'Die Atlantik-Brücke steuert die Medien',
  'Contergan galt als sicher für Schwangere',
];

class ClaimCheckScreen extends StatefulWidget {
  const ClaimCheckScreen({super.key, this.world = WBWorld.materie});

  /// World whose colours and examples the page uses.
  final WBWorld world;

  @override
  State<ClaimCheckScreen> createState() => _ClaimCheckScreenState();
}

class _ClaimCheckScreenState extends State<ClaimCheckScreen> {
  final _input = TextEditingController();
  String _claim = '';

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _search() => setState(() => _claim = _input.text.trim());

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: widget.world,
        title: 'Stimmt das?',
        children: [
          TextField(
            controller: _input,
            minLines: 1,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              labelText: 'Behauptung oder Link',
              labelStyle: TextStyle(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: _search,
            child: const Text('Prüfen'),
          ),
          if (_claim.isEmpty) ...[
            const SizedBox(height: 16),
            const Text('Oder tipp ein Beispiel an:',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in claimExamples[widget.world] ?? _materieExamples)
                  ActionChip(
                    label: Text(b),
                    labelStyle: const TextStyle(color: Colors.white70),
                    backgroundColor: const Color(0xFF1B1C21),
                    side: const BorderSide(color: Colors.white12),
                    onPressed: () {
                      _input.text = b;
                      _search();
                    },
                  ),
              ],
            ),
          ],
          if (_claim.isNotEmpty) ClaimCheckView(_claim, key: ValueKey(_claim)),
        ],
      );
}
