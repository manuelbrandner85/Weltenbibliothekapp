// "Rätselpfad": eight riddles about the places of the secret map. Every
// riddle is answered by a fact in the text of its place; solving it shows
// that text and opens the next riddle. The whole path gives points once.

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/besondere_orte.dart';
import '../../services/points_service.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/erklaert/erklaert_screen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

class Raetsel {
  const Raetsel(this.frage, this.loesung, this.auswahl);
  final String frage;

  /// Id of the place in [besondereOrte].
  final String loesung;

  /// Ids of all four choices, the answer among them.
  final List<String> auswahl;
}

const raetselPfad = <Raetsel>[
  Raetsel(
      'Zur Sommersonnenwende geht die Sonne in einer Linie mit meinem Eingang '
          'auf. Meine kleineren Steine kamen aus Wales.',
      'Stonehenge',
      ['Carnac-Steine', 'Stonehenge', 'Externsteine', 'Göbekli Tepe']),
  Raetsel(
      'Vor über 11.000 Jahren stellten Jäger meine Pfeiler auf, mit Füchsen, '
          'Schlangen und Geiern darauf.',
      'Göbekli Tepe',
      ['Teotihuacan', 'Nazca-Linien', 'Göbekli Tepe', 'Easter Island']),
  Raetsel(
      'Man baute mich für den Gott Vishnu, später wurde ich buddhistisch. Ein '
          'fast 200 Meter breiter Graben umgibt mich.',
      'Angkor Wat',
      ['Angkor Wat', 'Machu Picchu', 'Petra', 'Pyramiden von Gizeh']),
  Raetsel(
      'Meine Fassaden sind aus rotem Sandstein geschlagen. 1812 kam ein Mann '
          'als Araber verkleidet zu mir und erzählte Europa davon.',
      'Petra',
      ['Uluru', 'Sedona Vortex', 'Machu Picchu', 'Petra']),
  Raetsel(
      'Forscher suchten 2018 in meinem braunen Wasser nach Erbgut. Ein Saurier '
          'war nicht dabei, dafür sehr viele Aale.',
      'Loch Ness',
      ['Bermuda-Dreieck', 'Loch Ness', 'Bimini-Road', 'Plitvicka Jezera']),
  Raetsel(
      'Nach Regen spiegle ich den Himmel so genau, dass man keinen Horizont '
          'mehr sieht.',
      'Salar de Uyuni',
      ['Plitvicka Jezera', 'Uluru', 'Lichi Lava-Höhlen', 'Salar de Uyuni']),
  Raetsel(
      'Wie meine Erbauer sich nannten, weiß niemand. Die Azteken gaben mir den '
          'Namen: Ort, an dem Menschen zu Göttern werden.',
      'Teotihuacan',
      ['Angkor Wat', 'Teotihuacan', 'Machu Picchu', 'Mt Kailash']),
  Raetsel(
      'Pilger gehen rund 50 Kilometer um mich herum. Auf meinem Gipfel stand '
          'nach allem, was man weiß, noch niemand.',
      'Mt Kailash',
      ['Glastonbury Tor', 'Uluru', 'Mt Kailash', 'Externsteine']),
];

BesondererOrt? ortMitId(String id) {
  for (final o in besondereOrte) {
    if (o.id == id) return o;
  }
  return null;
}

class RaetselpfadScreen extends StatefulWidget {
  const RaetselpfadScreen({super.key});

  @override
  State<RaetselpfadScreen> createState() => _RaetselpfadScreenState();
}

class _RaetselpfadScreenState extends State<RaetselpfadScreen> {
  static const _kStand = 'raetselpfad_geloest_v1';

  int _geloest = 0;
  String? _falsch;
  bool _gezeigt = false;
  bool _geladen = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _geloest = (p.getInt(_kStand) ?? 0).clamp(0, raetselPfad.length);
        _geladen = true;
      });
    });
  }

  Future<void> _antwort(Raetsel r, String id) async {
    if (id != r.loesung) {
      HapticFeedback.lightImpact();
      setState(() => _falsch = id);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _falsch = null;
      _gezeigt = true;
    });
  }

  Future<void> _weiter() async {
    final n = _geloest + 1;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kStand, n);
    if (n == raetselPfad.length) {
      PointsService.instance.add('once', 'raetselpfad', 50).ignore();
    }
    if (!mounted) return;
    setState(() {
      _geloest = n;
      _gezeigt = false;
    });
  }

  Future<void> _neu() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kStand, 0);
    if (mounted) setState(() => _geloest = 0);
  }

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Rätselpfad',
      children: [
        if (!_geladen)
          const SizedBox(height: 200, child: WBLoading())
        else if (_geloest >= raetselPfad.length)
          ..._fertig()
        else
          ..._raetsel(raetselPfad[_geloest]),
      ],
    );
  }

  List<Widget> _raetsel(Raetsel r) {
    final ort = ortMitId(r.loesung);
    return [
      Text('Rätsel ${_geloest + 1} von ${raetselPfad.length}',
          style: erklaertSub),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: _geloest / raetselPfad.length,
        minHeight: 6,
        backgroundColor: Colors.white12,
        color: erklaertGold,
      ),
      const SizedBox(height: 18),
      Text('„${r.frage}“',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              height: 1.45,
              fontStyle: FontStyle.italic)),
      const SizedBox(height: 6),
      const Text('Welcher Ort ist das?', style: erklaertSub),
      const SizedBox(height: 14),
      if (!_gezeigt)
        for (final id in r.auswahl)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                side: BorderSide(
                    color: _falsch == id ? Colors.redAccent : Colors.white24),
                foregroundColor:
                    _falsch == id ? Colors.redAccent : Colors.white,
              ),
              onPressed: () => _antwort(r, id),
              child: Text(ortMitId(id)?.name ?? id,
                  style: const TextStyle(fontSize: 16)),
            ),
          ),
      if (_falsch != null && !_gezeigt)
        const Text(
            'Nicht ganz. Lies die Frage noch einmal und versuch es weiter.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
      if (_gezeigt && ort != null) ...[
        Text('Richtig: ${ort.name}, ${ort.land}',
            style: const TextStyle(
                color: erklaertGold,
                fontSize: 17,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(ort.text, style: erklaertText),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: erklaertGold,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(50)),
          onPressed: _weiter,
          child: Text(_geloest + 1 == raetselPfad.length
              ? 'Pfad abschließen'
              : 'Zum nächsten Rätsel'),
        ),
      ],
    ];
  }

  List<Widget> _fertig() => [
        const SizedBox(height: 20),
        const Icon(Icons.map_rounded, color: erklaertGold, size: 56),
        const SizedBox(height: 12),
        const Text('Du hast den ganzen Pfad gelöst',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
            'Acht Orte, acht Rätsel. Dafür gab es einmalig 50 Punkte. Auf der '
            'geheimen Karte findest du alle Orte mit Originalfoto.',
            textAlign: TextAlign.center,
            style: erklaertText),
        const SizedBox(height: 16),
        TextButton(onPressed: _neu, child: const Text('Noch einmal von vorn')),
      ];
}
