// Calendar of files that are still closed, with a bell for each day.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgen/sperrfristen.dart';
import '../../../services/sperrfrist_erinnerung.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

class SperrfristScreen extends StatefulWidget {
  const SperrfristScreen({super.key, this.jetzt});

  /// Only for tests.
  final DateTime? jetzt;

  @override
  State<SperrfristScreen> createState() => _SperrfristScreenState();
}

class _SperrfristScreenState extends State<SperrfristScreen> {
  Set<String> _an = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final an = await SperrfristErinnerung.gemerkte();
      if (mounted) setState(() => _an = an);
    } catch (_) {
      // The switches stay off; switching reports its own failure.
    }
  }

  Future<void> _setze(String id, bool an) async {
    var erlaubt = false;
    var gespeichert = true;
    try {
      erlaubt = await SperrfristErinnerung.setze(id, an);
    } catch (_) {
      gespeichert = false;
    }
    await _laden();
    if (!mounted || (gespeichert && (erlaubt || !an))) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(gespeichert
            ? 'Gemerkt. Dein Handy lässt aber gerade keine Mitteilungen dieser '
                'App zu. Erlaube sie in den Einstellungen.'
            : 'Das Speichern hat nicht geklappt. Bitte versuch es noch '
                'einmal.')));
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = widget.jetzt ?? DateTime.now();
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Die Sperre läuft ab',
      children: [
        const Text(
            'Viele Akten sind nur auf Zeit geheim. Hier siehst du, was als '
            'Nächstes öffnet. Mit der Erinnerung meldet sich die App an dem '
            'Tag.',
            style: verborgenText),
        const SizedBox(height: 8),
        for (final f in kommendeFristen(jetzt)) _zeile(f, jetzt),
      ],
    );
  }

  Widget _zeile(OffeneFrist f, DateTime jetzt) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${fristDatum(f)}, ${fristDauer(f, jetzt)}',
              style: const TextStyle(
                  color: verborgenGold,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(f.frist.titelFuer(f.am), style: verborgenName),
          const SizedBox(height: 4),
          Text(f.frist.textFuer(f.am), style: verborgenText),
          QuelleLink(f.frist.quelle.name, f.frist.quelle.url),
          if (f.frist.erinnerbar)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _an.contains(f.frist.id),
              onChanged: (v) => unawaited(_setze(f.frist.id, v)),
              title: const Text('Erinnere mich',
                  style: TextStyle(color: Colors.white, fontSize: 15)),
            ),
        ]),
      );
}
