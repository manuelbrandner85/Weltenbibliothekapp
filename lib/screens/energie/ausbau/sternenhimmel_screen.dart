// "Sternenhimmel live": choose a place, see what stands above it now, and
// open the sky that follows the phone.

import 'dart:async';

import '../../../data/energie/sternenhimmel_sagen.dart';
import '../../../services/energie/sternenhimmel_himmel.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../ursprung/planet/sternenhimmel_screen.dart' show NightSkyScreen;
import '../../ursprung/vergessen/urhimmel_screen.dart';
import 'kraftort_heute_teile_screen.dart';
import 'sternenhimmel_blick_screen.dart';

class SternenhimmelScreen extends StatefulWidget {
  const SternenhimmelScreen({super.key, this.ort, this.zeit});

  /// Fixed place and moment instead of the stored place and now.
  final MeinOrt? ort;
  final DateTime? zeit;

  @override
  State<SternenhimmelScreen> createState() => _SternenhimmelScreenState();
}

class _SternenhimmelScreenState extends State<SternenhimmelScreen> {
  MeinOrt? _ort;
  Himmel? _himmel;
  bool _laedt = true;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    MeinOrt? ort = widget.ort;
    try {
      ort ??= await MeinOrt.laden();
    } catch (e) {
      debugPrint('Sternenhimmel: $e');
    }
    if (!mounted) return;
    setState(() {
      _laedt = false;
      if (ort != null) _setzen(ort);
    });
  }

  void _setzen(MeinOrt ort) {
    _ort = ort;
    _himmel = Himmel(widget.zeit ?? DateTime.now(), ort.lat, ort.lng);
  }

  Future<void> _waehlen() async {
    final neu = await ortWaehlen(context,
        wozu: 'Der Himmel sieht an jedem Ort anders aus. Dein Ort bleibt auf '
            'dem Handy. Beim Eintippen fragt die App nur den freien '
            'Kartendienst OpenStreetMap nach dem Namen.');
    if (neu != null && mounted) setState(() => _setzen(neu));
  }

  Future<void> _oeffnen([HimmelsTreffer? ziel]) async {
    final ort = _ort;
    if (ort == null) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            SternenhimmelBlickScreen(ort: ort, ziel: ziel, zeit: widget.zeit)));
    if (mounted) setState(() => _setzen(ort));
  }

  @override
  Widget build(BuildContext context) {
    final ort = _ort;
    final himmel = _himmel;
    return AusbauSeite(
      titel: 'Sternenhimmel live',
      children: [
        const AusbauFoto('sternenhimmel',
            label: 'Mensch mit Handy unter der Milchstraße'),
        const SizedBox(height: 16),
        const Text(
            'Halte dein Handy zum Himmel. Du siehst, welche Sterne, Planeten '
            'und Sternbilder dort stehen, auch am Tag und durch Wolken '
            'hindurch.',
            style: geburtText),
        const SizedBox(height: 16),
        if (_laedt)
          const WissenLaden('Ich lade deinen Ort …')
        else if (ort == null || himmel == null) ...[
          FilledButton.icon(
            style: ausbauKnopf,
            onPressed: _waehlen,
            icon: const Icon(Icons.place, size: 20),
            label: const Text('Ort wählen'),
          ),
          const AusbauHinweis(
              'Ohne Ort weiß die App nicht, welcher Himmel über dir steht.'),
        ] else
          ..._mitOrt(ort, himmel),
        const SizedBox(height: 28),
        const Text('Wie die Milchstraße entstand', style: ausbauStark),
        const SizedBox(height: 6),
        const Text(sternenhimmelMilchstrasse, style: geburtText),
        const SizedBox(height: 28),
        const Text('Woher die Daten kommen', style: ausbauStark),
        const SizedBox(height: 6),
        const Text(
            'Sonne, Mond und Planeten berechnet die App selbst. Die Sterne '
            'stammen aus einem Sternkatalog, ihre Farben entsprechen der '
            'gemessenen Temperatur. Der Kompass im Handy kann neben Metall '
            'und Magneten um viele Grad falsch zeigen.',
            style: geburtKlein),
        const SizedBox(height: 6),
        const QuelleLink('Yale Bright Star Catalogue',
            'https://en.wikipedia.org/wiki/Bright_Star_Catalogue'),
        const QuelleLink('Sternbilder: d3-celestial, Olaf Frohn',
            'https://github.com/ofrohn/d3-celestial',
            lizenz: 'BSD'),
        const QuelleLink('Milchstraße: ESO/S. Brunier, Sterne entfernt',
            'https://www.eso.org/public/images/eso0932a/',
            lizenz: 'CC BY 4.0'),
        const QuelleLink('Kompass: World Magnetic Model, NOAA',
            'https://www.ncei.noaa.gov/products/world-magnetic-model'),
        const QuelleLink(sternenhimmelQuelleName, sternenhimmelQuelleUrl),
      ],
    );
  }

  List<Widget> _mitOrt(MeinOrt ort, Himmel himmel) {
    final planeten = [
      for (final k in himmel.koerper)
        if (k.hoehe > 3 &&
            const {'moon', 'mercury', 'venus', 'mars', 'jupiter', 'saturn'}
                .contains(k.schluessel))
          HimmelsTreffer.koerper(k.schluessel),
    ];
    final bilder = [
      for (final b in himmel.sichtbareBilder().take(6)) HimmelsTreffer.bild(b),
    ];
    final hell = himmel.sonnenHoehe > -6;
    final bestes = bilder.isEmpty ? null : bilder.first;
    return [
      FilledButton.icon(
        style: ausbauKnopf,
        onPressed: _oeffnen,
        icon: const Icon(Icons.star, size: 20),
        label: const Text('Himmel öffnen'),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          const Icon(Icons.place, size: 18, color: Colors.white60),
          const SizedBox(width: 8),
          Expanded(child: Text(ort.name, style: geburtText)),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _waehlen,
            child: const Text('Ändern',
                style: TextStyle(color: geburtAkzent, fontSize: 16)),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(hell ? 'Gerade über dir, noch vom Tag verdeckt' : 'Gerade über dir',
          style: ausbauStark),
      const SizedBox(height: 8),
      if (planeten.isEmpty)
        const Text('Mond und helle Planeten stehen gerade unter dem Horizont.',
            style: geburtText),
      for (final t in planeten) _zeile(himmel, t),
      const SizedBox(height: 14),
      const Text('Diese Sternbilder stehen am höchsten', style: ausbauStark),
      const SizedBox(height: 8),
      for (final t in bilder) _zeile(himmel, t),
      if (bestes != null) ...[
        const SizedBox(height: 18),
        SpiritForYou(
          meaning: 'Seit Jahrtausenden schauen Menschen zu diesen Bildern und '
              'erzählen sich dazu Geschichten. Über dir steht gerade '
              '${trefferName(bestes)}: '
              '${sternenhimmelSagen[bestes.bild]!.text}',
          today: hell
              ? 'Geh heute Abend, wenn es dunkel ist, fünf Minuten nach '
                  'draußen. Lass die Augen sich ans Dunkle gewöhnen und such '
                  'zuerst den hellsten Punkt.'
              : 'Geh jetzt fünf Minuten nach draußen. Lass die Augen sich '
                  'ans Dunkle gewöhnen und such '
                  '${trefferName(bestes)}.',
          question: 'Was geht dir durch den Kopf, wenn du hochschaust?',
          source: 'Sternenhimmel live',
        ),
      ],
      const SizedBox(height: 18),
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const UrhimmelScreen())),
        icon: const Icon(Icons.history, size: 20),
        label: const Text('Der Himmel der Ahnen'),
      ),
      const SizedBox(height: 8),
      // The same sky in the world Ursprung, with the space station, the
      // picture of the day and the eclipses. Linked both ways, not doubled.
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NightSkyScreen())),
        icon: const Icon(Icons.travel_explore, size: 20),
        label: const Text('Raumstation, Finsternisse und Bild des Tages'),
      ),
    ];
  }

  Widget _zeile(Himmel himmel, HimmelsTreffer t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => unawaited(trefferZeigen(context, himmel, t,
              zeigen: () => unawaited(_oeffnen(t)))),
          child: Row(
            children: [
              Icon(t.bild == null ? Icons.public : Icons.star_border,
                  size: 20, color: geburtAkzent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trefferName(t), style: geburtText),
                    Text(trefferLage(himmel, t), style: geburtKlein),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.white54),
            ],
          ),
        ),
      );
}
