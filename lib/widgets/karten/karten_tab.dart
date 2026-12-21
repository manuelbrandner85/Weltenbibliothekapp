// The world map of all four worlds: search, filters, photo markers with
// clusters, map styles, time slider, connection lines, places nearby, the
// AI guide, guided tours, suggestions and visited places. Each world brings
// its places, colours and categories; Materie and Energie add their own
// layers (ley lines, live pins) through the extension points below.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/karten_modell.dart';
import '../../data/karten_touren.dart';
import '../../data/karten_umzug.dart';
import '../../models/favorite.dart';
import '../../services/karten_besuche_service.dart';
import '../../services/karten_daten_service.dart';
import '../../services/spirit_sound.dart';
import '../../services/wikimedia_service.dart';
import '../live_pins_layer.dart';
import '../wb/wb_back_home.dart';
import '../welten/wissen_bausteine.dart';
import 'karten_bausteine.dart';
import 'karten_foto.dart';
import 'karten_live_pin.dart';
import 'karten_logik.dart';
import 'karten_menue.dart';
import 'karten_ort_seite.dart';
import 'karten_profil.dart';
import 'karten_stile.dart';
import 'karten_werkzeuge.dart';

/// One filter of the map.
class KartenKategorie {
  const KartenKategorie(this.id, this.label, this.icon, this.farbe);
  final String id;
  final String label;
  final IconData icon;
  final Color farbe;
}

class KartenTab extends StatefulWidget {
  const KartenTab({
    super.key,
    required this.world,
    required this.titel,
    required this.orte,
    required this.kategorien,
    required this.farbe,
    required this.flaeche,
    required this.punkteTitel,
    required this.leuteTitel,
    this.onNetz,
    this.start,
    this.startMitte = const LatLng(47, 5),
    this.startZoom = 3.2,
    this.zusatzLagen = const [],
    this.mehrWerkzeuge = const [],
    this.livePins = false,
    this.alteMerkIds,
    this.suchHinweis = 'Name oder Person',
    this.netzLaden = true,
    this.kacheln = true,
  });

  final WBWorld world;
  final String titel;
  final List<KartenOrt> orte;
  final List<KartenKategorie> kategorien;
  final Color farbe;
  final Color flaeche;
  final String punkteTitel;
  final String leuteTitel;

  /// Follows the links of a place further, for example in the Wikidata net.
  final void Function(BuildContext context, KartenOrt ort)? onNetz;

  /// Name of the place to open first.
  final String? start;
  final LatLng startMitte;
  final double startZoom;

  /// Extra map layers below the markers, for example ley lines.
  final List<Widget> zusatzLagen;

  /// Extra tools of one world in the menu on the left.
  final List<KartenWerkzeug> mehrWerkzeuge;

  /// Shows live pins and lets a long press send one.
  final bool livePins;

  /// Earlier bookmark ids of a place, so old bookmarks still match.
  final List<String> Function(KartenOrt o)? alteMerkIds;
  final String suchHinweis;

  /// Loads approved suggestions and chosen videos. Off in preview pictures.
  final bool netzLaden;

  /// Map pictures from the tile servers. Off only in preview tests,
  /// which have no network.
  final bool kacheln;

  @override
  State<KartenTab> createState() => _KartenTabState();
}

class _KartenTabState extends State<KartenTab>
    with SingleTickerProviderStateMixin {
  static const _kStil = 'karten_stil';

  final _karte = MapController();
  final _suche = TextEditingController();
  final LayerHitNotifier<KartenLinie> _treffer = ValueNotifier(null);
  // Created in initState: a lazy controller would first be built in
  // dispose() and ask a deactivated element for its ticker.
  late final AnimationController _blatt;

  KartenOrt? _ort;

  /// The place the page was opened for; back leaves the page from there.
  KartenOrt? _startOrt;
  String? _kategorie;
  String? _land;
  bool _kopfZu = false;
  int _reiter = 0;

  String _stil = 'satellit';
  bool _zeitAn = false;
  RangeValues _zeit = RangeValues(0, kartenEpochen.length - 1.0);
  bool _linienAn = false;

  /// Places picked by the guide or "nearby"; the others are shown faint.
  List<KartenOrt>? _auswahl;
  String _auswahlTitel = '';

  KartenTour? _tour;
  List<KartenOrt> _tourOrte = const [];
  int _tourSchritt = 0;
  bool _liest = false;
  SpiritSound? _stimme;

  List<KartenOrt> _dbOrte = const [];
  Map<String, KartenVideoWahl> _videoWahl = const {};

  String get _welt => widget.world.name;

  List<KartenOrt> get _alle => [...widget.orte, ..._dbOrte];

  bool get _zeitFilter =>
      _zeit.start > 0 || _zeit.end < kartenEpochen.length - 1;

  List<KartenOrt> get _sichtbar {
    var liste = [
      for (final o in _alle)
        if ((_kategorie == null || o.category == _kategorie) &&
            (_land == null || o.land == _land) &&
            o.passt(_suche.text))
          o,
    ];
    if (_zeitFilter) {
      liste = kartenImZeitraum(
        liste,
        kartenEpochen[_zeit.start.round()].von,
        kartenEpochen[_zeit.end.round()].bis,
      );
    }
    return liste;
  }

  /// Countries to filter by. Empty while many places of this map have no
  /// country: the filter would hide them without a word.
  late final List<String> _laender = () {
    final mit = [
      for (final o in widget.orte)
        if (o.land.isNotEmpty) o.land,
    ];
    if (mit.length < widget.orte.length * 0.9) return const <String>[];
    return mit.toSet().toList()..sort();
  }();

  KartenKategorie _art(KartenOrt o) => widget.kategorien.firstWhere(
        (k) => k.id == o.category,
        orElse: () => widget.kategorien.first,
      );

  int _anzahl(String? kategorie) => kategorie == null
      ? _alle.length
      : _alle.where((o) => o.category == kategorie).length;

  @override
  void initState() {
    super.initState();
    _blatt = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    KartenBesucheService.instance.laden();
    _stilLaden();
    if (widget.netzLaden) _netzLaden();
    final start = widget.start;
    if (start != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _oeffnen(start);
        setState(() => _startOrt = _ort);
      });
    }
  }

  Future<void> _stilLaden() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kStil);
    if (s != null && mounted) setState(() => _stil = kartenStil(s).id);
  }

  Future<void> _netzLaden() async {
    final orte = await KartenDatenService.instance.freigegebeneOrte(_welt);
    final videos = await KartenDatenService.instance.videoWahl(_welt);
    if (!mounted) return;
    final namen = {for (final o in widget.orte) o.name};
    setState(() {
      _dbOrte = [
        for (final o in orte)
          if (!namen.contains(o.name)) o,
      ];
      _videoWahl = videos;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kept alive behind another tab: the tour must not go on talking.
    // A page opened on top of the map does not count, there it may go on.
    final oben = ModalRoute.of(context)?.isCurrent ?? true;
    if (!TickerMode.of(context) && oben && _liest) {
      _liest = false;
      _stimme?.stop();
    }
  }

  @override
  void dispose() {
    _stimme?.stop();
    _stimme?.dispose();
    _blatt.dispose();
    _suche.dispose();
    _karte.dispose();
    _treffer.dispose();
    super.dispose();
  }

  void _oeffnen(String name) {
    for (final o in _alle) {
      if (o.name == name || o.alteNamen.contains(name)) return _waehlen(o);
    }
  }

  void _waehlen(KartenOrt o, {double zoom = 5.5}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _ort = o;
      _reiter = 0;
      _kopfZu = true;
    });
    _blatt.forward(from: 0);
    _karte.move(LatLng(o.lat, o.lng), zoom);
    _besuchen(o);
  }

  Future<void> _besuchen(KartenOrt o) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final neu = !KartenBesucheService.instance.istBesucht(_welt, o.name);
    final punkte = await KartenBesucheService.instance.besuchen(_welt, o.name);
    if (!neu || messenger == null || !mounted) return;
    messenger.showSnackBar(SnackBar(
      duration: const Duration(seconds: 2),
      content: Text(punkte > 0
          ? 'Neuer Ort entdeckt: +$punkte Punkte'
          : 'Neuer Ort entdeckt. Die Punkte für heute sind schon vergeben; '
              'sie kommen an einem der nächsten Tage dazu.'),
    ));
  }

  void _zu() {
    _blatt.reverse().then((_) {
      if (mounted) setState(() => _ort = null);
    });
  }

  // ---------- tools ----------

  Future<void> _stilWaehlen() async {
    final s = await kartenStilWaehlen(context,
        aktuell: _stil, farbe: widget.farbe, flaeche: widget.flaeche);
    if (s == null || !mounted) return;
    setState(() => _stil = s);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStil, s);
  }

  void _meldung(String text) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _naehe() async {
    final pos = await kartenPositionHolen(_meldung);
    if (pos == null || !mounted) return;
    final liste = kartenNaechste(_alle, pos.latitude, pos.longitude);
    setState(() {
      _auswahl = [for (final n in liste) n.ort];
      _auswahlTitel = 'In deiner Nähe';
    });
    final o = await kartenNaeheZeigen(context,
        liste: liste, farbe: widget.farbe, flaeche: widget.flaeche);
    if (o != null && mounted) _waehlen(o);
  }

  Future<void> _fuehrer() async {
    final a = await kartenFuehrerFragen(context,
        orte: _alle, farbe: widget.farbe, flaeche: widget.flaeche);
    if (a == null || a.orte.isEmpty || !mounted) return;
    setState(() {
      _auswahl = a.orte;
      _auswahlTitel = 'Antwort des Kartenführers';
    });
    _zeigeAlle(a.orte);
  }

  void _zeigeAlle(List<KartenOrt> orte) {
    if (orte.isEmpty) return;
    if (orte.length == 1) {
      _karte.move(LatLng(orte.first.lat, orte.first.lng), 6);
      return;
    }
    _karte.fitCamera(CameraFit.coordinates(
      coordinates: [for (final o in orte) LatLng(o.lat, o.lng)],
      padding: const EdgeInsets.fromLTRB(48, 140, 48, 200),
      maxZoom: 7,
    ));
  }

  Future<void> _tourWaehlen() async {
    final t = await kartenTourWaehlen(context,
        welt: _welt, orte: _alle, farbe: widget.farbe, flaeche: widget.flaeche);
    if (t == null || !mounted) return;
    final orte = kartenTourOrte(_alle, t.orte);
    if (orte.isEmpty) return;
    setState(() {
      _tour = t;
      _tourOrte = orte;
      _tourSchritt = 0;
      _auswahl = orte;
      _auswahlTitel = t.titel;
    });
    _tourZeigen();
  }

  void _tourZeigen() {
    final o = _tourOrte[_tourSchritt];
    _waehlen(o, zoom: 6);
    if (_liest) _vorlesen();
  }

  Future<void> _vorlesen() async {
    if (_tourOrte.isEmpty) return;
    final o = _tourOrte[_tourSchritt];
    _stimme ??= SpiritSound();
    await _stimme!.stop();
    final ok = await _stimme!
        .speak(kartenTourText(o, _tourSchritt + 1, _tourOrte.length));
    if (!ok && mounted) {
      setState(() => _liest = false);
      _meldung('Vorlesen geht auf diesem Gerät gerade nicht.');
    }
  }

  void _tourWeiter(int schritt) {
    if (schritt < 0 || schritt >= _tourOrte.length) return;
    setState(() => _tourSchritt = schritt);
    _tourZeigen();
  }

  void _tourEnde() {
    _stimme?.stop();
    setState(() {
      _tour = null;
      _tourOrte = const [];
      _liest = false;
      _auswahl = null;
    });
  }

  Future<void> _vorschlagen() async {
    final mitte = _karte.camera.center;
    final ok = await kartenOrtVorschlagen(context,
        welt: _welt,
        lat: mitte.latitude,
        lng: mitte.longitude,
        kategorien: widget.kategorien,
        farbe: widget.farbe,
        flaeche: widget.flaeche);
    if (ok == true && mounted) {
      _meldung(
          'Danke! Dein Vorschlag wird geprüft und erscheint danach auf der Karte.');
    }
  }

  /// The visible way to the live pin. Nothing is sent here: the user picks
  /// where the point goes and confirms it in the next sheet.
  Future<void> _livePunkt() async {
    final wahl = await kartenLivePunktWaehlen(context,
        farbe: widget.farbe, flaeche: widget.flaeche);
    if (wahl == null || !mounted) return;
    LatLng punkt;
    if (wahl == LivePunktWahl.standort) {
      final pos = await kartenPositionHolen(_meldung,
          ohneRecht: 'Ohne Erlaubnis für den Standort geht das nicht. Du '
              'kannst stattdessen die Mitte der Karte nehmen.');
      if (pos == null || !mounted) return;
      punkt = livePunktGerundet(pos.latitude, pos.longitude);
      _karte.move(punkt, 9);
    } else {
      punkt = _karte.camera.center;
    }
    if (!mounted) return;
    await kartenLivePinSenden(context, punkt,
        world: widget.world, accent: widget.farbe, flaeche: widget.flaeche);
  }

  void _linieErklaeren() {
    final hit = _treffer.value;
    if (hit == null || hit.hitValues.isEmpty) return;
    final l = hit.hitValues.first;
    final q = KartenQuelle.lesen(l.verbindung.quelle);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.flaeche,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l.a.name}  ↔  ${l.b.name}',
                  style: TextStyle(
                      color: widget.farbe,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                  l.verbindung.jahr.isEmpty
                      ? l.verbindung.was
                      : '${l.verbindung.jahr}: ${l.verbindung.was}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.5)),
              if (q.url.isNotEmpty) QuelleLink(q.name, q.url),
              const SizedBox(height: 8),
              Row(children: [
                for (final o in [l.a, l.b])
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _waehlen(o);
                      },
                      child: Text(o.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final orte = _sichtbar;
    final o = _ort;
    final auswahl = _auswahl;
    final sucht = !_kopfZu && _suche.text.trim().isNotEmpty;
    final linien = <KartenLinie>[
      if (_linienAn || o != null)
        for (final l in kartenLinien(_alle))
          if (_linienAn || l.a == o || l.b == o) l,
    ];
    // Back closes the open place, then the tour, before it leaves the map.
    final ortOffen = o != null && o != _startOrt;
    // Behind another tab the map leaves the back button alone.
    final schliessbar = (ortOffen || _tour != null) && TickerMode.of(context);
    return PopScope(
      canPop: !schliessbar,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !schliessbar) return;
        WBBackHome.taken(context);
        ortOffen ? _zu() : _tourEnde();
      },
      child: Stack(children: [
        ValueListenableBuilder<Set<String>>(
          valueListenable: KartenBesucheService.instance.besucht,
          builder: (context, besucht, _) => FlutterMap(
            mapController: _karte,
            options: MapOptions(
              initialCenter: widget.startMitte,
              initialZoom: widget.startZoom,
              minZoom: 2,
              maxZoom: 16,
              backgroundColor: Colors.black,
              onPositionChanged: (_, geste) {
                if (geste && !_kopfZu) setState(() => _kopfZu = true);
              },
              onLongPress: widget.livePins
                  ? (_, latlng) => kartenLivePinSenden(context, latlng,
                      world: widget.world,
                      accent: widget.farbe,
                      flaeche: widget.flaeche)
                  : null,
            ),
            children: [
              if (widget.kacheln) ...kartenStilLagen(context, _stil),
              if (widget.livePins)
                LivePinsLayer(world: _welt, accent: widget.farbe),
              ...widget.zusatzLagen,
              if (linien.isNotEmpty)
                GestureDetector(
                  onTap: _linieErklaeren,
                  child: PolylineLayer<KartenLinie>(
                    hitNotifier: _treffer,
                    polylines: [
                      for (final l in linien)
                        Polyline<KartenLinie>(
                          points: [
                            LatLng(l.a.lat, l.a.lng),
                            LatLng(l.b.lat, l.b.lng)
                          ],
                          strokeWidth: 2.5,
                          color: widget.farbe.withValues(alpha: 0.75),
                          pattern:
                              StrokePattern.dashed(segments: const [10, 6]),
                          hitValue: l,
                        ),
                    ],
                  ),
                ),
              kartenMarkerLageBauen([
                for (final p in orte)
                  _punkt(
                    p,
                    besucht:
                        KartenBesucheService.instance.istBesucht(_welt, p.name),
                    leise: auswahl != null && !auswahl.contains(p),
                  ),
              ], widget.farbe),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _kopfZu ? _kopfKlein(orte) : _kopf(orte),
            if (_zeitAn) _zeitLeiste(orte),
            if (auswahl != null && _tour == null) _auswahlLeiste(auswahl),
          ]),
        ),
        if (!sucht && o == null)
          Positioned(
            left: 0,
            right: 0,
            top: (_kopfZu ? 60 : 152) +
                (_zeitAn ? 112 : 0) +
                (auswahl != null && _tour == null ? 52 : 0),
            bottom: _tour != null ? 150 : 12,
            child: _menue(),
          ),
        if (orte.isEmpty)
          Positioned(
            left: 96,
            right: 16,
            top: 260,
            child: _leer(),
          ),
        if (_tour != null && o == null)
          Positioned(left: 0, right: 0, bottom: 0, child: _tourLeiste()),
        if (o != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(CurvedAnimation(
                      parent: _blatt, curve: Curves.easeOutCubic)),
              child: _detail(o),
            ),
          ),
      ]),
    );
  }

  KartenPunkt _punkt(KartenOrt p,
      {required bool besucht, required bool leise}) {
    final art = _art(p);
    final jahr = kartenJahr(p);
    return KartenPunkt(
      point: LatLng(p.lat, p.lng),
      bild: p.imageUrl,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: besucht ? '${p.name}, schon besucht' : p.name,
        child: GestureDetector(
          onTap: () => _waehlen(p),
          child: KartenMarker(
            farbe: art.farbe,
            icon: art.icon,
            bild: p.imageUrl,
            name: p.name,
            zeile: [
              if (jahr != null) kartenJahrText(jahr),
              if (p.land.isNotEmpty) p.land else art.label,
            ].join(' · '),
            gewaehlt: _ort?.name == p.name,
            besucht: besucht,
            leise: leise,
          ),
        ),
      ),
    );
  }

  Widget _menue() {
    final stil = kartenStil(_stil);
    return KartenMenue(
      farbe: widget.farbe,
      flaeche: widget.flaeche,
      onThema: (id) => setState(() => _kategorie = id),
      themen: [
        KartenThema(
          id: null,
          label: 'Alle Orte',
          icon: Icons.public,
          farbe: widget.farbe,
          anzahl: _anzahl(null),
          an: _kategorie == null,
        ),
        for (final k in widget.kategorien)
          if (_anzahl(k.id) > 0)
            KartenThema(
              id: k.id,
              label: k.label,
              icon: k.icon,
              farbe: k.farbe,
              anzahl: _anzahl(k.id),
              an: _kategorie == k.id,
            ),
      ],
      werkzeuge: [
        KartenWerkzeug(
          icon: stil.icon,
          label: 'Ansicht',
          hilfe: 'Kartenansicht: ${stil.label}',
          onTap: _stilWaehlen,
        ),
        if (widget.livePins)
          KartenWerkzeug(
            icon: Icons.location_on,
            label: 'Mein Punkt',
            hilfe: 'Meinen Live-Punkt setzen',
            onTap: _livePunkt,
          ),
        ...widget.mehrWerkzeuge,
        KartenWerkzeug(
          icon: Icons.my_location,
          label: 'In der Nähe',
          hilfe: 'Orte in meiner Nähe',
          onTap: _naehe,
        ),
        KartenWerkzeug(
          icon: Icons.history,
          label: 'Zeitleiste',
          hilfe: 'Zeitleiste',
          onTap: () => setState(() => _zeitAn = !_zeitAn),
          an: _zeitAn || _zeitFilter,
        ),
        KartenWerkzeug(
          icon: Icons.hub,
          label: 'Verbindungen',
          hilfe: 'Verbindungen zeigen',
          onTap: () => setState(() => _linienAn = !_linienAn),
          an: _linienAn,
        ),
        KartenWerkzeug(
          icon: Icons.smart_toy_rounded,
          label: 'Fragen',
          hilfe: 'Kartenführer fragen',
          onTap: _fuehrer,
        ),
        KartenWerkzeug(
          icon: Icons.explore,
          label: 'Touren',
          hilfe: 'Geführte Touren',
          onTap: _tourWaehlen,
          an: _tour != null,
        ),
        KartenWerkzeug(
          icon: Icons.place,
          label: 'Ort melden',
          hilfe: 'Ort vorschlagen',
          onTap: _vorschlagen,
        ),
      ],
    );
  }

  Widget _zeitLeiste(List<KartenOrt> orte) {
    final von = kartenEpochen[_zeit.start.round()];
    final bis = kartenEpochen[_zeit.end.round()];
    return Material(
      color: Colors.black.withValues(alpha: 0.82),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                von == bis ? von.label : '${von.label} bis ${bis.label}',
                style: TextStyle(
                    color: widget.farbe,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
            ),
            if (_zeitFilter)
              TextButton(
                onPressed: () => setState(
                    () => _zeit = RangeValues(0, kartenEpochen.length - 1.0)),
                child: const Text('Alle Zeiten'),
              ),
          ]),
          RangeSlider(
            values: _zeit,
            min: 0,
            max: kartenEpochen.length - 1.0,
            divisions: kartenEpochen.length - 1,
            activeColor: widget.farbe,
            labels: RangeLabels(von.label, bis.label),
            onChanged: (v) => setState(() => _zeit = v),
          ),
          if (_zeitFilter)
            Text(
              '${orte.length} Orte in dieser Zeit. Orte ohne bekanntes Jahr '
              'sind ausgeblendet.',
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
        ]),
      ),
    );
  }

  Widget _auswahlLeiste(List<KartenOrt> auswahl) => Material(
        color: widget.farbe.withValues(alpha: 0.92),
        child: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(children: [
            Expanded(
              child: Text('$_auswahlTitel: ${auswahl.length} Orte',
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
            IconButton(
              tooltip: 'Auswahl aufheben',
              icon: const Icon(Icons.close, color: Colors.black),
              onPressed: () => setState(() => _auswahl = null),
            ),
          ]),
        ),
      );

  Widget _leer() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.flaeche.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: widget.farbe.withValues(alpha: 0.4)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Mit diesen Filtern steht kein Ort auf der Karte.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 15)),
          TextButton(
            onPressed: () => setState(() {
              _suche.clear();
              _kategorie = null;
              _land = null;
              _zeit = RangeValues(0, kartenEpochen.length - 1.0);
            }),
            child: const Text('Filter zurücksetzen'),
          ),
        ]),
      );

  Widget _tourLeiste() {
    final t = _tour!;
    final o = _tourOrte[_tourSchritt];
    return Material(
      color: widget.flaeche,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    '${t.titel} · Station ${_tourSchritt + 1} von ${_tourOrte.length}',
                    style: TextStyle(
                        color: widget.farbe,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                Text(o.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Row(children: [
                  IconButton(
                    tooltip: 'Vorige Station',
                    onPressed: _tourSchritt == 0
                        ? null
                        : () => _tourWeiter(_tourSchritt - 1),
                    icon: const Icon(Icons.chevron_left),
                    color: widget.farbe,
                  ),
                  IconButton(
                    tooltip: _liest ? 'Vorlesen aus' : 'Vorlesen',
                    onPressed: () {
                      setState(() => _liest = !_liest);
                      if (_liest) {
                        _vorlesen();
                      } else {
                        _stimme?.stop();
                      }
                    },
                    icon: Icon(
                        _liest ? Icons.stop_circle : Icons.record_voice_over),
                    color: widget.farbe,
                  ),
                  TextButton(
                    onPressed: () => _waehlen(o, zoom: 6),
                    child: const Text('Ansehen'),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Nächste Station',
                    onPressed: _tourSchritt >= _tourOrte.length - 1
                        ? null
                        : () => _tourWeiter(_tourSchritt + 1),
                    icon: const Icon(Icons.skip_next),
                    color: widget.farbe,
                  ),
                  IconButton(
                    tooltip: 'Tour beenden',
                    onPressed: _tourEnde,
                    icon: const Icon(Icons.close),
                    color: Colors.white70,
                  ),
                ]),
              ]),
        ),
      ),
    );
  }

  Widget _kopfKlein(List<KartenOrt> orte) => Material(
        color: Colors.black.withValues(alpha: 0.78),
        child: InkWell(
          onTap: () => setState(() => _kopfZu = false),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Icon(Icons.search, color: widget.farbe, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${orte.length} Orte, suchen und filtern',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: widget.farbe,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.expand_more, color: widget.farbe, size: 22),
            ]),
          ),
        ),
      );

  Widget _kopf(List<KartenOrt> orte) {
    final sucht = _suche.text.trim().isNotEmpty;
    final besucht = KartenBesucheService.instance.anzahl(_welt);
    return Material(
      color: Colors.black.withValues(alpha: 0.86),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.titel,
                style: TextStyle(
                    color: widget.farbe,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text(
              '${orte.length} von ${_alle.length} Orten · $besucht besucht',
              style: const TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _suche,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: widget.suchHinweis,
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: sucht
                        ? IconButton(
                            tooltip: 'Suche leeren',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => setState(_suche.clear),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_laender.isNotEmpty)
                PopupMenuButton<String>(
                  tooltip: 'Nach Land filtern',
                  initialValue: _land ?? '',
                  color: widget.flaeche,
                  onSelected: (l) =>
                      setState(() => _land = l.isEmpty ? null : l),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: '', child: Text('Alle Länder')),
                    for (final l in _laender)
                      PopupMenuItem(value: l, child: Text(l)),
                  ],
                  child: Container(
                    constraints:
                        const BoxConstraints(minHeight: 48, maxWidth: 120),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Flexible(
                        child: Text(_land ?? 'Land',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                TextStyle(color: widget.farbe, fontSize: 14)),
                      ),
                      Icon(Icons.expand_more, color: widget.farbe),
                    ]),
                  ),
                ),
            ]),
            if (sucht)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 4),
                  children: [
                    if (orte.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Dazu steht kein Ort auf der Karte.',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                      ),
                    for (final o in orte)
                      KartenWeg(
                        icon: _art(o).icon,
                        titel: o.name,
                        text: o.land.isEmpty ? _art(o).label : o.land,
                        farbe: _art(o).farbe,
                        onTap: () => _waehlen(o),
                      ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _detail(KartenOrt o) {
    final art = _art(o);
    final wahl = _videoWahl[o.name];
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.62,
      decoration: WBBoxDecoration(
        world: widget.world,
        color: widget.flaeche,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 0),
          child: Row(children: [
            Icon(art.icon, color: art.farbe, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  Text([art.label, if (o.land.isNotEmpty) o.land].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: art.farbe, fontSize: 14)),
                ],
              ),
            ),
            KartenMerken(
              key: ValueKey('merken_${o.name}'),
              farbe: art.farbe,
              alteIds: [
                for (final n in o.alteNamen) 'map_${_welt}_$n',
                // The place stood on another map before.
                for (final k in kartenOrtFrueher(_welt, o.name)) ...[
                  'map_${k.replaceFirst('|', '_')}',
                  if (k.startsWith('materie|')) 'map_${k.substring(8)}',
                ],
                ...?widget.alteMerkIds?.call(o),
              ],
              favorit: Favorite(
                id: 'map_${_welt}_${o.name}',
                type: FavoriteType.source,
                title: o.name,
                description: o.description,
                url: o.imageUrl,
                createdAt: DateTime.now(),
                metadata: {
                  'lat': o.lat,
                  'lng': o.lng,
                  'category': o.category,
                  'world': _welt,
                },
              ),
            ),
            IconButton(
              tooltip: 'Schließen',
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: _zu,
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final (i, t)
                in const ['Überblick', 'Bilder', 'Videos'].indexed)
              Expanded(child: _reiterKnopf(t, i, art.farbe)),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey('${o.name}$_reiter'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: switch (_reiter) {
              1 => KartenBilder(
                  key: ValueKey('bilder_${o.name}'),
                  fest: [if (o.imageUrl != null) o.imageUrl!, ...o.bilder],
                  suche: o.name,
                  farbe: art.farbe,
                ),
              2 => KartenVideos(
                  key: ValueKey('videos_${o.name}'),
                  ids: o.videos,
                  suche: o.name,
                  farbe: art.farbe,
                  wahlId: wahl?.videoId,
                  wahl: wahl?.video,
                ),
              _ => KartenOrtText(
                  ort: o,
                  world: widget.world,
                  farbe: art.farbe,
                  kategorie: art.label,
                  punkteTitel: widget.punkteTitel,
                  leuteTitel: widget.leuteTitel,
                  onZiel: _oeffnen,
                  onNetz: widget.onNetz,
                ),
            },
          ),
        ),
      ]),
    );
  }

  Widget _reiterKnopf(String label, int i, Color farbe) {
    final an = _reiter == i;
    return Semantics(
      button: true,
      selected: an,
      child: InkWell(
        onTap: () => setState(() => _reiter = i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                  color: an ? farbe : Colors.white24, width: an ? 2 : 1),
            ),
          ),
          child: Text(label,
              style: TextStyle(
                  color: an ? Colors.white : Colors.white60,
                  fontSize: 14,
                  fontWeight: an ? FontWeight.w600 : FontWeight.normal)),
        ),
      ),
    );
  }
}

/// Text part of a place: what it is, facts, people, links, files, sources.
class KartenOrtText extends StatelessWidget {
  const KartenOrtText({
    super.key,
    required this.ort,
    required this.world,
    required this.farbe,
    required this.punkteTitel,
    required this.leuteTitel,
    this.kategorie = '',
    this.onZiel,
    this.onNetz,
  });

  final KartenOrt ort;
  final WBWorld world;
  final Color farbe;
  final String punkteTitel;
  final String leuteTitel;

  /// Label of the category, shown in the short profile.
  final String kategorie;

  /// Goes to another place of the same map.
  final void Function(String name)? onZiel;
  final void Function(BuildContext context, KartenOrt ort)? onNetz;

  static const _text =
      TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ort.imageUrl case final String bild) ...[
          KartenFoto(
            bild,
            height: 170,
            width: double.infinity,
            borderRadius: BorderRadius.circular(12),
          ),
          KartenFotoNachweis(bild),
        ],
        Text(ort.founded,
            style: TextStyle(color: farbe, fontSize: 14, height: 1.4)),
        const SizedBox(height: 10),
        KartenProfil(ort: ort, kategorie: kategorie, farbe: farbe),
        KartenFliesstext(ort.description, style: _text),
        KartenZeitleiste(ort.zeitleiste, farbe: farbe),
        if (ort.punkte.isNotEmpty) ...[
          WissenTitel(punkteTitel),
          for (final p in ort.punkte)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p, style: _text),
            ),
        ],
        if (ort.leute.isNotEmpty) ...[
          WissenTitel(leuteTitel),
          for (final p in ort.leute)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.person_outline, color: farbe, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p, style: _text)),
                ],
              ),
            ),
        ],
        if (ort.verbindungen.isNotEmpty) ...[
          const WissenTitel('Verbindungen'),
          for (final v in ort.verbindungen) _verbindung(context, v),
        ],
        if (onNetz != null) ...[
          const SizedBox(height: 8),
          KartenWeg(
            icon: Icons.hub_outlined,
            titel: 'Im Netz weiterverfolgen',
            text: 'Personen und Firmen rund um diesen Ort aus Wikidata',
            farbe: farbe,
            onTap: () => onNetz!(context, ort),
          ),
        ],
        KartenWikipedia(ort, farbe: farbe),
        KartenAkten(ort.akten, world: world, farbe: farbe),
        KartenMehrDazu(
            key: ValueKey('mehr_${ort.name}'),
            ort: ort,
            welt: world.name,
            farbe: farbe),
        KartenAuch(ort.auch, farbe: farbe),
        KartenQuellen(ort.quellen),
      ],
    );
  }

  Widget _verbindung(BuildContext context, KartenVerbindung v) {
    final q = KartenQuelle.lesen(v.quelle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KartenWeg(
          icon: Icons.share_outlined,
          titel: v.ziel,
          text: v.jahr.isEmpty ? v.was : '${v.jahr}: ${v.was}',
          farbe: farbe,
          onTap: () => onZiel == null
              ? kartenOrtOeffnen(context, world.name, v.ziel)
              : onZiel!(v.ziel),
        ),
        QuelleLink(q.name, q.url),
      ],
    );
  }
}

/// Checked pictures first, more from Wikimedia Commons when asked for.
class KartenBilder extends StatefulWidget {
  const KartenBilder({
    super.key,
    required this.fest,
    required this.suche,
    required this.farbe,
  });
  final List<String> fest;
  final String suche;
  final Color farbe;

  @override
  State<KartenBilder> createState() => _KartenBilderState();
}

class _KartenBilderState extends State<KartenBilder> {
  List<String> _mehr = const [];
  bool _laedt = false;
  bool _gesucht = false;

  Future<void> _suchen() async {
    setState(() => _laedt = true);
    final neu = await WikimediaService.instance.searchImages(widget.suche);
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _gesucht = true;
      _mehr = [
        for (final u in neu)
          if (!widget.fest.contains(u)) u,
      ];
    });
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final u in widget.fest) _bild(u),
          if (widget.fest.isEmpty && !_gesucht)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Für diesen Ort gibt es noch kein freies Bild.',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ),
          if (_mehr.isNotEmpty) ...[
            const WissenTitel('Auf Wikimedia Commons gefunden'),
            for (final u in _mehr) _bild(u),
          ],
          if (_gesucht && _mehr.isEmpty)
            const Text('Gerade wurde nichts Weiteres gefunden.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          if (!_gesucht)
            TextButton.icon(
              onPressed: _laedt ? null : _suchen,
              icon: _laedt
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: widget.farbe),
                    )
                  : const Icon(Icons.search),
              label: const Text('Weitere Bilder suchen'),
              style: TextButton.styleFrom(
                foregroundColor: widget.farbe,
                minimumSize: const Size(48, 48),
              ),
            ),
        ],
      );

  Widget _bild(String u) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KartenFoto(
            u,
            width: double.infinity,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(12),
          ),
          KartenFotoNachweis(u),
        ],
      );
}
