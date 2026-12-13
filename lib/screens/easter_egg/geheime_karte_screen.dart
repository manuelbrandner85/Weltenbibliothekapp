// "Geheime Karte": places with photo and story; a place can be ticked as
// visited.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/besondere_orte.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';

const _besucht = 'Besucht';

class GeheimeKarteScreen extends StatefulWidget {
  const GeheimeKarteScreen({super.key});

  @override
  State<GeheimeKarteScreen> createState() => _GeheimeKarteScreenState();
}

class _GeheimeKarteScreenState extends State<GeheimeKarteScreen> {
  static const _kBesucht = 'mystic_visited_v1';

  Set<String> _war = {};
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    try {
      final p = await SharedPreferences.getInstance();
      final roh = p.getString(_kBesucht);
      if (roh == null || !mounted) return;
      final ids = (jsonDecode(roh) as List).whereType<String>();
      setState(() => _war = {..._war, ...ids});
    } catch (e) {
      debugPrint('places: $e');
    }
  }

  Future<void> _sichere() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kBesucht, jsonEncode(_war.toList()));
    } catch (e) {
      debugPrint('places: $e');
    }
  }

  void _setze(BesondererOrt o, bool war) {
    setState(() => war ? _war.add(o.id) : _war.remove(o.id));
    _sichere();
  }

  @override
  Widget build(BuildContext context) {
    final gruppen = {for (final o in besondereOrte) o.gruppe};
    final liste = [
      for (final o in besondereOrte)
        if (_filter.isEmpty ||
            (_filter == _besucht ? _war.contains(o.id) : o.gruppe == _filter))
          o,
    ];
    final war = besondereOrte.where((o) => _war.contains(o.id)).length;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Geheime Karte',
      children: [
        Text(
          '${besondereOrte.length} Orte, über die man seit langer Zeit '
          'erzählt. Du erfährst auch, was man heute über sie weiß.',
          style: erklaertText,
        ),
        const SizedBox(height: 6),
        Text(
          war == 1
              ? 'An einem Ort warst du schon'
              : 'An $war Orten warst du schon',
          style: erklaertSub,
        ),
        const SizedBox(height: 12),
        FilterZeile(
          namen: ['', ...gruppen, _besucht],
          gewaehlt: _filter,
          onWahl: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 8),
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'Noch kein Ort. Öffne einen Ort und schalte „Ich war hier“ ein.',
              style: erklaertText,
            ),
          ),
        for (final o in liste)
          BildZeile(
            oben: o.land,
            titel: o.name,
            unter: _war.contains(o.id) ? '${o.gruppe}, besucht' : o.gruppe,
            bild: o.bild?.datei,
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => BesondererOrtScreen(
                  o,
                  besucht: _war.contains(o.id),
                  onBesucht: (war) => _setze(o, war),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class BesondererOrtScreen extends StatefulWidget {
  const BesondererOrtScreen(this.ort,
      {super.key, required this.besucht, required this.onBesucht});

  final BesondererOrt ort;
  final bool besucht;
  final ValueChanged<bool> onBesucht;

  @override
  State<BesondererOrtScreen> createState() => _BesondererOrtScreenState();
}

class _BesondererOrtScreenState extends State<BesondererOrtScreen> {
  late bool _war = widget.besucht;

  @override
  Widget build(BuildContext context) {
    final o = widget.ort;
    return WBSubPage(
      world: WBWorld.neutral,
      title: o.name,
      children: [
        Text(o.land, style: const TextStyle(color: erklaertGold, fontSize: 14)),
        const SizedBox(height: 10),
        if (o.bild case final bild?) AktenBildKarte(WBWorld.neutral, bild),
        Text(o.text, style: erklaertText),
        const SizedBox(height: 10),
        for (final q in o.quellen) QuelleLink(q.name, q.url),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: erklaertGold,
          title: const Text('Ich war hier',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          value: _war,
          onChanged: (w) {
            setState(() => _war = w);
            widget.onBesucht(w);
          },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.map),
          label: const Text('In Google Maps öffnen'),
          onPressed: () => oeffneQuelle(
              context,
              'https://www.google.com/maps/search/?api=1'
              '&query=${o.lat},${o.lng}'),
        ),
        VerweisListe(o.verweise),
      ],
    );
  }
}
