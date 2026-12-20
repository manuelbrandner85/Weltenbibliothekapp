// "Die Welt heute": the earth from space and five events with their source.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/erklaert/erklaert_modell.dart';
import '../../services/world_today.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../utils/wb_network_image.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/erklaert/verweis_zeile.dart';
import '../shared/unified_world_map_screen.dart';
import 'claim_check_screen.dart' show openSource;

class WorldTodayScreen extends StatefulWidget {
  /// With [pick] a tap returns the event instead of opening the map.
  const WorldTodayScreen({super.key, this.pick = false});

  final bool pick;

  @override
  State<WorldTodayScreen> createState() => _WorldTodayScreenState();
}

class _WorldTodayScreenState extends State<WorldTodayScreen> {
  List<WorldEvent>? _events;
  EarthPicture? _earth;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    loadEarthPicture().then((p) {
      if (mounted) setState(() => _earth = p);
    });
    try {
      final events = await loadWorldToday();
      if (mounted) {
        setState(() {
          _events = events;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _tap(WorldEvent e) {
    if (widget.pick) {
      Navigator.of(context).pop(e);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            UnifiedWorldMapScreen(world: 'materie', lat: e.lat, lon: e.lon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final earth = _earth;
    final events = _events;
    const grey = TextStyle(color: Colors.white70, fontSize: 14);
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Die Welt heute',
      onRefresh: _load,
      children: [
        if (earth != null) ...[
          Center(
            child: SizedBox.square(
              dimension: 260,
              child: Image(
                image: wbNetworkImage(earth.url),
                semanticLabel: 'Die Erde vom Weltraum aus',
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          Text(
            'Neuestes Foto der Erde: NASA EPIC, ${dayAndTime(earth.taken)}',
            textAlign: TextAlign.center,
            style: grey,
          ),
          const SizedBox(height: 12),
        ],
        if (_failed)
          const Text(
              'Die Meldungen laden gerade nicht. Zieh nach unten, um es noch einmal zu versuchen.',
              style: grey)
        else if (events == null)
          const WBListLoading()
        else if (events.isEmpty)
          const Text('Heute gibt es keine neuen Meldungen.', style: grey),
        for (final e in events ?? const <WorldEvent>[])
          Row(
            children: [
              Expanded(
                child: WBLinkRow(
                  accent: Colors.white70,
                  link: WBTodayLink(
                    icon: Icons.location_on,
                    label: e.title,
                    sub: '${e.source}, ${dayAndTime(e.when)}',
                    onTap: () => _tap(e),
                  ),
                ),
              ),
              if (!widget.pick)
                TextButton(
                  onPressed: () => openSource(e.url),
                  child: const Text('Quelle'),
                ),
            ],
          ),
        if (!widget.pick)
          const VerweisListe([
            Verweis('Das Magnetfeld und die wandernden Pole', 'erklaert',
                'wissenschaft/magnetfeld'),
          ], titel: 'Zum Verstehen'),
      ],
    );
  }
}
