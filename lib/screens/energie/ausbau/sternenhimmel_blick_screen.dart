// The sky over the whole screen: follows the phone or the finger, answers a
// tap, and can be turned back and forth by twelve hours.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../data/energie/sternenhimmel_sagen.dart';
import '../../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../../services/energie/sternenhimmel_himmel.dart';
import '../../../services/energie/sternenhimmel_lage.dart';
import '../../../services/himmel_jetzt.dart' show kompass;
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../ursprung/planet/sternenhimmel_astro.dart';
import '../../ursprung/planet/sternenhimmel_daten.dart';
import '../jahreslauf/sternnamen_screen.dart';
import 'kraftort_heute_teile_screen.dart';
import 'sternenhimmel_maler_screen.dart';

/// Name shown for something in the sky.
String trefferName(HimmelsTreffer t) {
  if (t.koerper case final String k) return _koerperNamen[k] ?? k;
  if (t.nr case final int nr) return urSternNamen[nr] ?? 'Stern';
  return urBildNamen[t.bild] ?? 'Sternbild';
}

const _koerperNamen = {
  'sun': 'Sonne',
  'moon': 'Mond',
  'mercury': 'Merkur',
  'venus': 'Venus',
  'mars': 'Mars',
  'jupiter': 'Jupiter',
  'saturn': 'Saturn',
  'uranus': 'Uranus',
  'neptune': 'Neptun',
};

Richtung? trefferRichtung(Himmel h, HimmelsTreffer t) {
  if (t.koerper case final String k) return h.koerperMit(k).richtung;
  if (t.nr case final int nr) return h.sternNr[nr]?.richtung;
  if (t.bild case final String b) return h.mitte(b);
  return null;
}

/// "Im Südosten, 34 Grad hoch."
String trefferLage(Himmel h, HimmelsTreffer t) {
  final d = trefferRichtung(h, t);
  if (d == null) return '';
  final (hoehe, azimut) = hoeheAzimut(d);
  if (hoehe < 0) return 'Gerade unter dem Horizont.';
  if (hoehe > 80) return 'Fast genau über dir.';
  return 'Im ${kompass(azimut)}, ${hoehe.round()} Grad hoch.';
}

class SternenhimmelBlickScreen extends StatefulWidget {
  const SternenhimmelBlickScreen({
    super.key,
    required this.ort,
    this.ziel,
    this.zeit,
    this.richtung,
    this.sensoren = true,
  });

  final MeinOrt ort;

  /// Start with this in the middle, then the finger moves the sky.
  final HimmelsTreffer? ziel;

  /// Fixed moment instead of now.
  final DateTime? zeit;

  /// Start direction: height and azimuth.
  final (double, double)? richtung;
  final bool sensoren;

  @override
  State<SternenhimmelBlickScreen> createState() =>
      _SternenhimmelBlickScreenState();
}

class _SternenhimmelBlickScreenState extends State<SternenhimmelBlickScreen> {
  late final ValueNotifier<Blick> _blick;
  final _weite = ValueNotifier<double>(70);
  late Himmel _himmel;
  double _hoehe = 30;
  double _azimut = 180;

  StreamSubscription<AccelerometerEvent>? _schwere;
  StreamSubscription<MagnetometerEvent>? _magnet;
  final _schwereRuhig = Glaetter();
  final _magnetRuhig = Glaetter();
  Richtung? _letzterMagnet;
  bool _folgt = false;
  bool _kamEtwas = false;
  Timer? _warten;
  Timer? _uhr;
  double _missweisung = 0;

  /// The person pushed the sky into place by this many degrees.
  double _versatz = 0;

  double _stunden = 0;
  bool _tageslicht = false;
  bool _linien = true;
  HimmelsTreffer? _auswahl;
  String? _hinweis;
  double _weiteAnfang = 70;
  Offset _finger = Offset.zero;

  DateTime get _zeit => (widget.zeit ?? DateTime.now())
      .add(Duration(minutes: (_stunden * 60).round()));

  @override
  void initState() {
    super.initState();
    _rechnen();
    final ziel = widget.ziel;
    final d = ziel == null ? null : trefferRichtung(_himmel, ziel);
    if (d != null) {
      final (h, a) = hoeheAzimut(d);
      _hoehe = h.clamp(-5.0, 85.0);
      _azimut = a;
      _auswahl = ziel;
    } else if (widget.richtung case final (double, double) r) {
      _hoehe = r.$1;
      _azimut = r.$2;
    }
    _blick = ValueNotifier(Blick.nach(_hoehe, _azimut));
    try {
      _missweisung = missweisung(widget.ort.lat, widget.ort.lng,
          _zeit.year + (_zeit.month - 0.5) / 12);
    } catch (e) {
      debugPrint('Sternenhimmel: $e');
    }
    unawaited(SystemChrome.setPreferredOrientations(
        const [DeviceOrientation.portraitUp]));
    if (widget.sensoren && ziel == null) _folgen();
    if (widget.zeit == null) {
      _uhr = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(_rechnen);
      });
    }
  }

  void _rechnen() =>
      _himmel = Himmel(_zeit, widget.ort.lat, widget.ort.lng);

  @override
  void dispose() {
    _uhr?.cancel();
    _sensorenAus();
    // The same as in main.dart.
    unawaited(SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]));
    _blick.dispose();
    _weite.dispose();
    super.dispose();
  }

  // --- Following the phone ---

  void _folgen() {
    _sensorenAus();
    _kamEtwas = false;
    _folgt = true;
    _hinweis = null;
    try {
      _magnet = magnetometerEventStream(
              samplingPeriod: SensorInterval.gameInterval)
          .listen((e) => _letzterMagnet = _magnetRuhig.dazu([e.x, e.y, e.z]),
              onError: (Object _) => _keineSensoren(), cancelOnError: true);
      _schwere = accelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval)
          .listen((e) => _lage([e.x, e.y, e.z]),
              onError: (Object _) => _keineSensoren(), cancelOnError: true);
    } catch (e) {
      debugPrint('Sternenhimmel: $e');
      scheduleMicrotask(_keineSensoren);
      return;
    }
    _warten = Timer(const Duration(seconds: 3), () {
      if (!_kamEtwas) _keineSensoren();
    });
  }

  void _lage(Richtung a) {
    final g = _schwereRuhig.dazu(a);
    final m = _letzterMagnet;
    if (m == null || !mounted) return;
    final b = blickAusSensoren(g, m);
    if (b == null) return;
    _kamEtwas = true;
    _blick.value = b.gedreht(_missweisung + _versatz);
  }

  void _sensorenAus() {
    _warten?.cancel();
    unawaited(_schwere?.cancel());
    unawaited(_magnet?.cancel());
    _schwere = null;
    _magnet = null;
  }

  void _keineSensoren() {
    _sensorenAus();
    if (!mounted) return;
    setState(() {
      _folgt = false;
      _hinweis = 'Dein Handy meldet keine Himmelsrichtung. Zieh den Himmel '
          'einfach mit dem Finger.';
    });
  }

  void _umschalten() {
    if (_folgt) {
      _sensorenAus();
      // Stay where the phone looked, but upright.
      final (h, a) = hoeheAzimut(_blick.value.vorn);
      setState(() {
        _folgt = false;
        _hoehe = h;
        _azimut = a;
        _blick.value = Blick.nach(h, a);
      });
    } else {
      setState(_folgen);
    }
  }

  // --- Finger ---

  void _ziehen(ScaleUpdateDetails d, Size groesse) {
    if (d.pointerCount > 1) {
      _weite.value = (_weiteAnfang / d.scale).clamp(20.0, 110.0);
    }
    final weg = d.localFocalPoint - _finger;
    _finger = d.localFocalPoint;
    final jeGrad =
        Bildflaeche(_blick.value, groesse.width, groesse.height, _weite.value)
            .jeGrad;
    final (h, _) = hoeheAzimut(_blick.value.vorn);
    final seitlich =
        weg.dx / jeGrad / math.max(0.25, math.cos(h * math.pi / 180));
    if (_folgt) {
      _versatz -= seitlich;
      return;
    }
    _azimut = (_azimut - seitlich) % 360;
    _hoehe = (_hoehe + weg.dy / jeGrad).clamp(-30.0, 89.0);
    _blick.value = Blick.nach(_hoehe, _azimut);
  }

  void _tippen(Offset ort, Size groesse) {
    final f =
        Bildflaeche(_blick.value, groesse.width, groesse.height, _weite.value);
    final t =
        himmelsTreffer(_himmel, f.richtung(ort.dx, ort.dy), 26 / f.jeGrad);
    setState(() => _auswahl = t);
    if (t != null) unawaited(trefferZeigen(context, _himmel, t));
  }

  @override
  Widget build(BuildContext context) {
    final istHell = _himmel.sonnenHoehe > -6;
    final hinweis = _hinweis ??
        (istHell && !_tageslicht
            ? 'Gerade ist es hell. Du siehst den Himmel, als wäre es dunkel.'
            : null);
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(builder: (context, c) {
        final groesse = c.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'Sternenhimmel über ${widget.ort.name}. Eine Liste zum '
                  'Vorlesen steht auf der Seite davor.',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _tippen(d.localPosition, groesse),
                onScaleStart: (d) {
                  _weiteAnfang = _weite.value;
                  _finger = d.localFocalPoint;
                },
                onScaleUpdate: (d) => _ziehen(d, groesse),
                child: CustomPaint(
                  painter: SternenMaler(
                    himmel: _himmel,
                    blick: _blick,
                    weite: _weite,
                    tageslicht: _tageslicht,
                    linien: _linien,
                    mondElongation: moonPhase(_zeit).elongation,
                    auswahl: _auswahl,
                    schrift: DefaultTextStyle.of(context).style.fontFamily,
                    schriftSkala: MediaQuery.textScalerOf(context)
                            .scale(14)
                            .clamp(14.0, 18.2) /
                        14,
                  ),
                ),
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _oben()),
            Positioned(
                bottom: 0, left: 0, right: 0, child: _unten(hinweis, istHell)),
          ],
        );
      }),
    );
  }

  Widget _oben() => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xCC000000), Color(0x00000000)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Zurück',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Expanded(
                child: Text(widget.ort.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ausbauStark),
              ),
              IconButton(
                tooltip: _linien ? 'Namen ausblenden' : 'Namen zeigen',
                onPressed: () => setState(() => _linien = !_linien),
                icon: Icon(_linien ? Icons.visibility : Icons.visibility_off,
                    color: Colors.white),
              ),
            ],
          ),
        ),
      );

  Widget _unten(String? hinweis, bool istHell) {
    final z = _zeit;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xE6000000), Color(0x00000000)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hinweis != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(hinweis, style: geburtKlein),
                ),
              if (_folgt)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                      'Halte das Handy zum Himmel. Passt die Richtung nicht, '
                      'zieh den Himmel zur Seite, bis er stimmt.',
                      style: geburtKlein),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                        '${datumLang(z)}, ${uhrzeit(z)} Uhr',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15)),
                  ),
                  if (_stunden != 0)
                    TextButton(
                      onPressed: () => setState(() {
                        _stunden = 0;
                        _rechnen();
                      }),
                      child: const Text('Jetzt',
                          style: TextStyle(color: ausbauGold, fontSize: 15)),
                    ),
                ],
              ),
              Slider(
                value: _stunden,
                min: -12,
                max: 12,
                divisions: 96,
                activeColor: ausbauGold,
                inactiveColor: Colors.white24,
                semanticFormatterCallback: (v) =>
                    '${v.toStringAsFixed(1).replaceAll('.', ',')} Stunden',
                onChanged: (v) => setState(() {
                  _stunden = v;
                  _rechnen();
                }),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: ausbauLeise,
                    onPressed: _umschalten,
                    icon: Icon(_folgt ? Icons.touch_app : Icons.explore,
                        size: 20),
                    label: Text(_folgt ? 'Mit dem Finger' : 'Handy folgen'),
                  ),
                  if (istHell)
                    OutlinedButton.icon(
                      style: ausbauLeise,
                      onPressed: () =>
                          setState(() => _tageslicht = !_tageslicht),
                      icon: Icon(_tageslicht ? Icons.star : Icons.wb_sunny,
                          size: 20),
                      label: Text(_tageslicht ? 'Sterne zeigen' : 'Tageslicht'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells about what was tapped.
Future<void> trefferZeigen(BuildContext context, Himmel h, HimmelsTreffer t,
        {VoidCallback? zeigen}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ausbauFlaeche,
      constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(trefferName(t),
                  style: ausbauStark.copyWith(fontSize: 20)),
              const SizedBox(height: 4),
              Text(trefferLage(h, t), style: geburtKlein),
              const SizedBox(height: 12),
              ..._erklaerung(context, h, t),
              if (zeigen != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: ausbauKnopf,
                  onPressed: () {
                    Navigator.pop(context);
                    zeigen();
                  },
                  icon: const Icon(Icons.visibility, size: 20),
                  label: const Text('Am Himmel zeigen'),
                ),
              ],
            ],
          ),
        ),
      ),
    );

List<Widget> _erklaerung(BuildContext context, Himmel h, HimmelsTreffer t) {
  if (t.koerper case final String k) {
    if (k == 'sun') {
      return const [
        Text(
            'Die Sonne ist auch ein Stern, nur ganz nah. Alle anderen Sterne '
            'hier sind so weit weg, dass sie Punkte bleiben.',
            style: geburtText),
        SizedBox(height: 10),
        Text(
            'Schau nie direkt in die Sonne, auch nicht durch eine dunkle '
            'Brille.',
            style: geburtText),
      ];
    }
    if (k == 'moon') {
      final p = moonPhase(h.utc);
      return [
        Text(
            '${p.name}. ${p.illuminationPercent} Prozent seiner Scheibe sind '
            'beleuchtet, er ${p.waxing ? 'nimmt zu' : 'nimmt ab'}.',
            style: geburtText),
        const SizedBox(height: 10),
        const Text(
            'Im Bild ist er größer als am Himmel, damit du seine Form '
            'erkennst. In Wahrheit deckt ihn dein kleiner Finger am '
            'ausgestreckten Arm ab.',
            style: geburtKlein),
      ];
    }
    final p = kPlanetProfiles[trefferName(t)];
    return [
      if (p != null) ...[
        Text(p.mythology, style: geburtText),
        const SizedBox(height: 10),
        Text('Durchmesser ${p.diameter}, Umlauf um die Sonne ${p.orbit}.',
            style: geburtText),
        const SizedBox(height: 6),
        const QuelleLink(kFactSheetSource, kFactSheetUrl),
      ],
      const SizedBox(height: 6),
      const Text(
          'So erkennst du Planeten: Sie leuchten ruhig, Sterne funkeln.',
          style: geburtKlein),
    ];
  }
  if (t.nr case final int nr) {
    return [
      Text(sternenhimmelSterne[nr] ?? 'Ein heller Stern.', style: geburtText),
      if (nr == 1165) ..._quelle(null),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const SternnamenScreen())),
        icon: const Icon(Icons.menu_book, size: 20),
        label: const Text('Woher die Namen kommen'),
      ),
    ];
  }
  final sage = sternenhimmelSagen[t.bild];
  return [
    if (sage != null) ...[
      Text(sage.text, style: geburtText),
      ..._quelle(sage),
    ],
  ];
}

List<Widget> _quelle(SternSage? s) => [
      const SizedBox(height: 10),
      QuelleLink(s?.quelle ?? sternenhimmelQuelleName,
          s?.url ?? sternenhimmelQuelleUrl),
    ];
