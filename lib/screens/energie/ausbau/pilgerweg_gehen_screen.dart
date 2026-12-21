// A walk outside: counts steps with the motion sensor or metres with the
// position, and brings them onto the chosen pilgrim way.

import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../data/energie/pilgerweg_modell.dart';
import '../../../services/energie/pilgerweg_stand.dart';
import '../../../services/energie/pilgerweg_zaehler.dart';
import '../../../services/practice_audio.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_material.dart';
import 'kraftort_heute_teile_screen.dart';

class PilgerGehenScreen extends StatefulWidget {
  const PilgerGehenScreen({super.key, required this.weg, required this.stand});

  final PilgerWeg weg;
  final PilgerStand stand;

  @override
  State<PilgerGehenScreen> createState() => _PilgerGehenScreenState();
}

class _PilgerGehenScreenState extends State<PilgerGehenScreen>
    with WidgetsBindingObserver {
  final _audio = PracticeAudio();
  Schrittzaehler? _schritte;
  Streckenzaehler? _strecke;
  StreamSubscription<AccelerometerEvent>? _sensor;
  StreamSubscription<Position>? _orte;
  Timer? _uhr;
  DateTime? _start;

  /// Last time the sensor spoke, to notice when the phone stopped counting.
  DateTime? _zuletzt;
  Duration _luecke = Duration.zero;

  /// The running walk as it stands in the passport.
  PilgerEintrag? _eintrag;
  bool _ungesichert = false;
  bool _wartet = false;
  bool _endet = false;
  String? _meldung;

  bool get _laeuft => _start != null;

  double get _meter {
    final s = _schritte;
    if (s != null) return s.schritte * widget.stand.schrittCm / 100;
    return _strecke?.meter ?? 0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_laeuft && state != AppLifecycleState.resumed) unawaited(_sichern());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _uhr?.cancel();
    unawaited(_sensor?.cancel());
    unawaited(_orte?.cancel());
    _audio.dispose();
    super.dispose();
  }

  void _los() {
    _audio.begin();
    var takt = 0;
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (++takt % 20 == 0) unawaited(_sichern());
    });
    setState(() {
      _start = DateTime.now();
      _zuletzt = null;
      _luecke = Duration.zero;
      _eintrag = null;
      _ungesichert = false;
      _wartet = false;
      _meldung = null;
    });
  }

  void _mitSchritten() {
    final z = _schritte = Schrittzaehler();
    _strecke = null;
    _los();
    try {
      _sensor = accelerometerEventStream(
              samplingPeriod: const Duration(milliseconds: 20))
          .listen((e) {
        final jetzt = DateTime.now();
        final pause = jetzt.difference(_zuletzt ?? jetzt);
        if (pause > const Duration(seconds: 5)) _luecke += pause;
        _zuletzt = jetzt;
        z.messung(e.timestamp.microsecondsSinceEpoch / 1e6, e.x, e.y, e.z);
      },
              onError: (Object _) => unawaited(_abbruch(
                  'Dein Handy gibt der App keinen Bewegungssensor. Miss '
                  'stattdessen die Strecke oder trag deine Schritte von Hand '
                  'ein.')),
              cancelOnError: true);
    } catch (e) {
      debugPrint('Pilgerweg: $e');
      unawaited(_abbruch('Der Bewegungssensor ließ sich nicht starten.'));
    }
  }

  /// Null when the position may be used, otherwise the reason in words.
  Future<String?> _standortFehlt() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return 'Der Standort ist am Handy ausgeschaltet. Schalte ihn ein und '
            'versuch es noch einmal.';
      }
      var darf = await Geolocator.checkPermission();
      if (darf == LocationPermission.denied) {
        darf = await Geolocator.requestPermission();
      }
      if (darf == LocationPermission.denied ||
          darf == LocationPermission.deniedForever) {
        return 'Ohne deinen Standort geht das nicht. Du kannst ihn in den '
            'Einstellungen des Handys erlauben oder deine Schritte zählen.';
      }
      return null;
    } catch (e) {
      debugPrint('Pilgerweg: $e');
      return 'Der Standort ließ sich nicht starten.';
    }
  }

  Future<void> _mitStandort() async {
    setState(() {
      _wartet = true;
      _meldung = null;
    });
    final fehler = await _standortFehlt();
    if (!mounted) return;
    if (fehler != null) {
      setState(() {
        _wartet = false;
        _meldung = fehler;
      });
      return;
    }
    final z = _strecke = Streckenzaehler();
    _schritte = null;
    _los();
    _orte = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, distanceFilter: 5),
    ).listen((p) {
      z.ort(p.timestamp.millisecondsSinceEpoch / 1000, p.latitude, p.longitude,
          p.accuracy);
    },
        onError: (Object _) => unawaited(_abbruch(
            'Der Standort ist ausgefallen. Was du bis dahin gegangen bist, '
            'steht in deinem Pilgerpass.')),
        cancelOnError: true);
  }

  /// Writes the running walk down, so that nothing is lost.
  Future<void> _sichern() async {
    final start = _start;
    final m = _meter;
    if (start == null || m <= 0) return;
    final alt = _eintrag;
    if (alt != null && alt.meter == m && !_ungesichert) return;
    final neu = PilgerEintrag(
        start, m, _schritte != null ? PilgerArt.schritte : PilgerArt.standort);
    if (alt != null) widget.stand.weg(widget.weg.id, alt);
    widget.stand.dazu(widget.weg.id, neu);
    _eintrag = neu;
    try {
      await widget.stand.sichern();
      _ungesichert = false;
    } catch (e) {
      debugPrint('Pilgerweg: $e');
      _ungesichert = true;
      if (mounted) {
        setState(() => _meldung = 'Das Speichern hat nicht geklappt. Lass die '
            'Seite offen, die App versucht es gleich noch einmal.');
      }
    }
  }

  Future<void> _aus() async {
    _uhr?.cancel();
    await _sensor?.cancel();
    await _orte?.cancel();
    _sensor = null;
    _orte = null;
    _audio.hush();
    await _sichern();
  }

  Future<void> _abbruch(String warum) async {
    await _aus();
    if (!mounted) return;
    setState(() {
      _start = null;
      _wartet = false;
      _meldung = warum;
    });
  }

  Future<void> _fertig() async {
    if (_endet) return;
    _endet = true;
    await _aus();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        // The back button also brings the walk home.
        canPop: !_laeuft,
        onPopInvokedWithResult: (weg, _) {
          if (!weg) unawaited(_fertig());
        },
        child: AusbauSeite(
          titel: _laeuft ? 'Du bist unterwegs' : 'Losgehen',
          children: _laeuft ? _unterwegs() : _auswahl(),
        ),
      );

  List<Widget> _auswahl() {
    final meldung = _meldung;
    return [
      const Text(
          'Jeder Schritt vor deiner Haustür bringt dich auf dem Pilgerweg '
          'genauso weit voran.',
          style: geburtText),
      const SizedBox(height: 18),
      FilledButton.icon(
        style: ausbauKnopf,
        onPressed: _wartet ? null : _mitSchritten,
        icon: const Icon(Icons.sensors, size: 20),
        label: const Text('Schritte zählen'),
      ),
      const SizedBox(height: 6),
      Text(
          'Der Bewegungssensor erkennt deinen Gang. Trag das Handy in der '
          'Hand oder in der Tasche. Ein Schritt zählt als '
          '${widget.stand.schrittCm} Zentimeter.',
          style: geburtKlein),
      const SizedBox(height: 18),
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: _wartet ? null : () => unawaited(_mitStandort()),
        icon: const Icon(Icons.my_location, size: 20),
        label: Text(_wartet ? 'Einen Moment …' : 'Strecke messen'),
      ),
      const SizedBox(height: 6),
      const Text(
          'Misst draußen die Strecke über den Standort. Wo du gehst, wird '
          'nicht gespeichert, nur die Meter. Fahrten zählen nicht mit.',
          style: geburtKlein),
      if (meldung != null) AusbauHinweis(meldung),
      const SizedBox(height: 18),
      const Text('Gut zu wissen', style: ausbauStark),
      const SizedBox(height: 6),
      const Text(
          'Die App zählt nur, solange diese Seite offen ist. Geht der '
          'Bildschirm aus, hören manche Handys auf zu zählen. Stell die '
          'Bildschirmzeit für den Spaziergang länger ein. Oder geh einfach '
          'los und trag danach ein, was dein Schrittzähler zeigt.',
          style: geburtText),
    ];
  }

  List<Widget> _unterwegs() {
    final s = _schritte;
    final o = _strecke;
    final km = widget.stand.km(widget.weg.id) +
        (_meter - (_eintrag?.meter ?? 0)) / 1000;
    final naechste = widget.weg.naechste(km);
    final meldung = _meldung;
    final zeit = DateTime.now().difference(_start ?? DateTime.now());
    final pause = (_luecke.inSeconds / 60).ceil();
    return [
      const SizedBox(height: 20),
      Center(
        child: FittedBox(
          child: Text(
            s != null ? '${s.schritte}' : pilgerStrecke(_meter / 1000),
            style: const TextStyle(
                color: Colors.white, fontSize: 64, fontWeight: FontWeight.w300),
          ),
        ),
      ),
      Text(
          s != null
              ? 'Schritte, ${pilgerStrecke(_meter / 1000)}'
              : 'mit Standort gemessen',
          textAlign: TextAlign.center,
          style: geburtText),
      const SizedBox(height: 6),
      Text(
          'Zeit ${zeit.inMinutes}:'
          '${'${zeit.inSeconds % 60}'.padLeft(2, '0')}',
          textAlign: TextAlign.center,
          style: geburtKlein),
      const SizedBox(height: 24),
      Text(
          naechste == null
              ? 'Du bist am Ziel.'
              : 'Noch ${pilgerStrecke(naechste.km - km)} bis '
                  '${naechste.name}.',
          textAlign: TextAlign.center,
          style: ausbauStark),
      if (s != null && !s.geht)
        const AusbauHinweis(
            'Geh gleichmäßig los. Nach acht Schritten beginnt die Zählung, '
            'die ersten acht zählen mit.'),
      if (o != null && !o.hatOrt)
        const AusbauHinweis(
            'Ich warte auf einen genauen Standort. Draußen unter freiem '
            'Himmel geht es am schnellsten.'),
      if (o != null && o.zuSchnell)
        const AusbauHinweis(
            'Das letzte Stück war schneller, als man geht. Es zählt nicht '
            'mit.'),
      if (_luecke.inSeconds >= 30)
        AusbauHinweis(
            'Dein Handy hat etwa ${pause == 1 ? 'eine Minute' : '$pause '
                'Minuten'} lang nicht gezählt. Meist war der Bildschirm aus. '
            'Was fehlt, kannst du später von Hand eintragen.'),
      if (meldung != null) AusbauHinweis(meldung),
      const SizedBox(height: 28),
      FilledButton.icon(
        style: ausbauKnopf,
        onPressed: () => unawaited(_fertig()),
        icon: const Icon(Icons.stop, size: 20),
        label: const Text('Ankommen und sichern'),
      ),
    ];
  }
}
