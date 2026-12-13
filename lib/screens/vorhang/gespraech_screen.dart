// Play through a conversation: read the sentence, choose an answer, see what
// happens. Nothing is stored.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/vorhang/gespraeche.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 17, height: 1.5);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

class GespraecheScreen extends StatelessWidget {
  const GespraecheScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Gespräche durchspielen',
        children: [
          const Text(
              'Hier kannst du üben, ohne dass etwas passiert. Lies, was der '
              'andere sagt, und such dir eine Antwort aus.',
              style: _leise),
          const SizedBox(height: 10),
          for (final g in vorhangGespraeche)
            WBLinkRow(
              accent: _gold,
              link: WBTodayLink(
                icon: Icons.forum_outlined,
                label: g.titel,
                sub: g.lage,
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => GespraechScreen(g)),
                ),
              ),
            ),
        ],
      );
}

class GespraechScreen extends StatefulWidget {
  const GespraechScreen(
    this.gespraech, {
    super.key,
    this.zurueck = 'Zu den anderen Gesprächen',
    this.lob = 'Klar und ruhig gesagt.',
    this.schluss = const [],
  });
  final Gespraech gespraech;
  final String zurueck;

  /// Said before the outcome of the clear answer.
  final String lob;

  /// Shown on the last page, for example sources.
  final List<Widget> schluss;

  @override
  State<GespraechScreen> createState() => _GespraechScreenState();
}

class _GespraechScreenState extends State<GespraechScreen> {
  int _bei = 0;
  GespraechAntwort? _wahl;

  void _zu(int schritt) => setState(() {
        _bei = schritt;
        _wahl = null;
      });

  @override
  Widget build(BuildContext context) {
    final g = widget.gespraech;
    final knopf = FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: Colors.black,
      minimumSize: const Size.fromHeight(52),
    );
    if (_bei >= g.schritte.length) {
      return WBSubPage(
        world: WBWorld.vorhang,
        title: g.titel,
        children: [
          const Text('Zum Mitnehmen', style: _leise),
          const SizedBox(height: 8),
          Text(g.merke, style: _text),
          ...widget.schluss,
          const SizedBox(height: 20),
          FilledButton(
            style: knopf,
            onPressed: () => Navigator.maybePop(context),
            child: Text(widget.zurueck),
          ),
          TextButton(
              onPressed: () => _zu(0), child: const Text('Noch einmal')),
        ],
      );
    }
    final schritt = g.schritte[_bei];
    return WBSubPage(
      world: WBWorld.vorhang,
      title: g.titel,
      children: [
        if (_bei == 0) ...[
          Text(g.lage, style: _leise),
          const SizedBox(height: 14),
        ],
        Text(schritt.satz, style: _text),
        const SizedBox(height: 14),
        for (final a in schritt.antworten) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(14),
              foregroundColor: Colors.white,
              side: BorderSide(
                width: _wahl == a ? 2 : 1,
                color: _wahl == a ? _gold : Colors.white24,
              ),
            ),
            onPressed: () => setState(() => _wahl = a),
            child: Text(a.sagen),
          ),
          if (_wahl == a)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
              child: Text(
                  a.klar ? '${widget.lob} ${a.folge}' : a.folge,
                  style: _text),
            ),
          const SizedBox(height: 10),
        ],
        if (_wahl != null) ...[
          const Text('Du kannst auch die anderen Antworten antippen.',
              style: _leise),
          const SizedBox(height: 12),
          FilledButton(
            style: knopf,
            onPressed: () => _zu(_bei + 1),
            child: const Text('Weiter'),
          ),
        ],
      ],
    );
  }
}
