// "Stimmt das?": what published fact checks say about a claim.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/claim_check.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'kaninchenbau/models/thread.dart' show FactCheck;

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
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14)),
                    PlainText(
                      'Geprüft von ${c.publisher}: ${c.verdict}',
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
                  onPressed: () =>
                      setState(() => _known.remove(widget.claim)),
                  child: const Text('Noch einmal'),
                ),
              ],
            );
          }
          final r = snap.data;
          if (r == null) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Suche Faktenchecks …', style: grey),
            );
          }
          if (r.empty) {
            return const Text(
              'Dazu gibt es noch keinen veröffentlichten Faktencheck. '
              'Das heißt nicht, dass es stimmt oder falsch ist.',
              style: grey,
            );
          }
          return Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _side('Dafür spricht', r.pro),
                _side('Dagegen spricht', r.contra),
                if (r.open.isNotEmpty) _side('Noch offen', r.open),
                const SizedBox(height: 8),
                const Text(
                    'Achte darauf, ob wirklich deine Aussage geprüft wurde. '
                    'Du entscheidest selbst.',
                    style: grey),
              ],
            ),
          );
        },
      );
}

class ClaimCheckScreen extends StatefulWidget {
  const ClaimCheckScreen({super.key});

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
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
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
          if (_claim.isNotEmpty) ClaimCheckView(_claim, key: ValueKey(_claim)),
        ],
      );
}
